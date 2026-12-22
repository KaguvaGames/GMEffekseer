/* GMEffekseer for HTML5: the same functions as the C++ of the other platforms (source/src), on top of Effekseer's own web
 * runtime (EffekseerForWebGL). That runtime is in the Included Files effekseer.min.js and effekseer.wasm, and is fetched
 * when effekseer_init is called. It draws straight into GameMaker's WebGL context, into the surface that is the target.
 *
 * What the web runtime does differently: it plays an effect's sounds itself (Web Audio), has no layers (hidden handles
 * stand in for them while drawing) and doesn't count the particles of one handle. Its world is right-handed: everything
 * is mirrored in z on the way in, so that effects look as on the other platforms.
 */
var GMEffekseer_web = (function () {
    'use strict';
    var OK = 0, NOT_READY = -1, INVALID_HANDLE = -2, INVALID_DATA = -4, INVALID_ARGUMENT = -5, NOT_SUPPORTED = -6, GRAPHICS = -7, FULL = -8;
    var TOLD_EFFECT = 0, TOLD_END = 1;
    var RAD = Math.PI / 180;
    var enc = new TextEncoder(), dec = new TextDecoder('utf-8');

    var api = {}, error = '';
    var runtime = false;    // effekseer.min.js and its WebAssembly are there
    var state = 0;          // 0 effekseer_init was not called, 1 fetching, 2 ready, -1 failed
    var turn = 0;           // counts effekseer_init and effekseer_shutdown: what was started before is not ours any more
    var ctx = null, gl = null, max_instances = 8000, squares = 8000;
    var effects = {}, handles = {}, next_effect = 0, next_handle = 0;
    var mode = 0, ppu = 32;
    var listener = null, told = [], queued = [], loading = null;

    function fail(code, why) { error = why; return code; }
    function finite(v) { return typeof v === 'number' && isFinite(v); }
    // GameMaker's numbers can be objects { type, value } or 64-bit ones
    function num(v) { return typeof v === 'number' ? v : v !== null && typeof v === 'object' && typeof v.value === 'number' ? v.value : Number(v); }
    function ready() { return state === 2; }
    function not_ready() { return fail(NOT_READY, state === 1 ? 'Effekseer\'s web runtime is still on its way' : 'effekseer_init was not called, or failed'); }

    // The folder this file is in: the Included Files are beside it
    var home = (function () {
        if (typeof document === 'undefined') return '';
        var s = document.currentScript && document.currentScript.src;
        if (!s) {
            var all = document.getElementsByTagName('script');
            for (var i = 0; i < all.length; i++) if (/GMEffekseer\.js([?#]|$)/.test(all[i].src)) s = all[i].src;
        }
        return s ? s.replace(/[?#].*$/, '').replace(/[^\/]*$/, '') : new URL('html5game/', document.baseURI).href;
    })();

    // ------------------------------------------------------------------------------------------------- telling the game
    // One call of the game's function, as code_gen/core/GMExtWire.h writes it: handle, "run", an array of 4 tagged values
    var TAG_ARRAY = 254, TAG_S32 = 6, TAG_STRING = 11, RUN = 1;
    function put_u32(o, v) { o.push(v & 255, v >> 8 & 255, v >> 16 & 255, v >>> 24); }
    function put_text(o, s) {
        var b = enc.encode(s);
        o.push(TAG_STRING);
        put_u32(o, b.length);
        for (var i = 0; i < b.length; i++) o.push(b[i]);
        o.push(0);
    }
    function tell(what, id, name, json) {
        if (!listener) return;
        var o = Array.prototype.slice.call(listener);
        o.push(RUN, TAG_ARRAY, 4, 0, TAG_S32);
        put_u32(o, what);
        o.push(TAG_S32);
        put_u32(o, id);
        put_text(o, name);
        put_text(o, json);
        told.push(o);
    }

    // ------------------------------------------------------------------------------------------------- argument buffers
    function reader(ab) {
        var v = new DataView(ab), at = 0;
        return {
            s32: function () { var x = v.getInt32(at, true); at += 4; return x; },
            f64: function () { var x = v.getFloat64(at, true); at += 8; return x; },
            text: function () { var n = v.getUint32(at, true); var s = dec.decode(new Uint8Array(ab, at + 4, n)); at += 5 + n; return s; }
        };
    }
    // size -1: up to the end
    function bytes(b, offset, size) {
        var have = b ? Math.min(b.size, b.ab.byteLength) : 0;
        if (size < 0) size = have - offset;
        if (b && offset >= 0 && size > 0 && offset + size <= have) return new Uint8Array(b.ab, offset, size).slice();
        fail(INVALID_ARGUMENT, size + ' bytes at ' + offset + ' don\'t fit in a buffer of ' + have);
        return null;
    }
    function f32s(b, n) {
        if (!b || Math.min(b.size, b.ab.byteLength) < n * 4) return null;
        return new Float32Array(b.ab.slice(0, n * 4));
    }

    // ----------------------------------------------------------------------------------------------------- the runtime
    function script(url) {
        return new Promise(function (done, failed) {
            if (window.effekseer && window.effekseer.createContext) { done(); return; }
            var s = document.createElement('script');
            s.src = url;
            s.onload = function () { if (window.effekseer && window.effekseer.createContext) done(); else failed(new Error(url + ' is not Effekseer\'s web runtime')); };
            s.onerror = function () { failed(new Error(url + ' was not found')); };
            document.head.appendChild(s);
        });
    }
    function wasm(url) {
        return new Promise(function (done, failed) {
            if (runtime) { done(); return; }
            window.effekseer.initRuntime(url, function () { runtime = true; done(); }, function () { failed(new Error(url + ' did not start')); });
        });
    }
    function begin(mine) {
        if (mine !== turn) return;
        var c = document.getElementById('canvas') || document.querySelector('canvas');
        gl = c && (c.getContext('webgl2') || c.getContext('webgl'));
        if (!gl) throw new Error('the game does not draw with WebGL');
        ctx = window.effekseer.createContext();
        ctx.init(gl, { instanceMaxCount: max_instances, squareMaxCount: squares, enablePremultipliedAlpha: false });
        // GameMaker's own WebGL state is put back after every drawing
        ctx.setRestorationOfStatesFlag(true);
        ctx.setResourceLoader(load_file);
        state = 2;
        for (var id in effects) if (effects[id].state === 1) open(+id);
    }
    function broken(e, mine) {
        if (mine !== turn) return;
        state = -1;
        error = 'Effekseer\'s web runtime did not start: ' + (e && e.message || e);
        console.error('GMEffekseer: ' + error);
        for (var id in effects) if (effects[id].state === 1) { effects[id].state = 3; effects[id].bytes = null; tell(TOLD_EFFECT, +id, error, ''); }
    }

    // Files that an effect names: fetched beside the page, in the effect's folder. Included Files may have small letters
    function power_of_two(image) {
        var w = 1, h = 1;
        while (w < image.width) w *= 2;
        while (h < image.height) h *= 2;
        if (w === image.width && h === image.height) return image;
        var c = document.createElement('canvas');
        c.width = w;
        c.height = h;
        c.getContext('2d').drawImage(image, 0, 0, image.width, image.height, 0, 0, w, h);
        return c;
    }
    function kind(path) {
        var e = (path.split('?')[0].match(/\.[^.\/]*$/) || [''])[0].toLowerCase();
        return e === '.efkmodel' || e === '.mqo' ? 'models' : e === '.efkmat' || e === '.efkmatd' ? 'materials' : e === '.wav' || e === '.ogg' ? 'sounds' :
            e === '.efkcurve' ? 'curves' : 'textures';
    }
    function fetch_file(url, picture, done, failed) {
        if (picture) {
            var img = new Image();
            img.onload = function () { done(power_of_two(img)); };
            img.onerror = failed;
            img.src = url;
            return;
        }
        var x = new XMLHttpRequest();
        x.open('GET', url, true);
        x.responseType = 'arraybuffer';
        x.onload = function () { if (x.status >= 200 && x.status < 300 || x.status === 0 && x.response) done(x.response); else failed(); };
        x.onerror = failed;
        x.send(null);
    }
    function load_file(url, onload, onerror) {
        var k = kind(url), picture = k === 'textures' && !/\.dds$/i.test(url.split('?')[0]);
        if (loading) { var n = loading.rel[url] || url, list = loading.info[k]; if (list.indexOf(n) < 0) list.push(n); }
        // the part after the page's folder in small letters
        var name = url.indexOf(home) === 0 ? url.slice(home.length) : url.replace(/^.*\//, '');
        var lower = url.slice(0, url.length - name.length) + name.toLowerCase();
        fetch_file(url, picture, onload, function () {
            if (lower === url) { if (onerror) onerror('not found', url); return; }
            fetch_file(lower, picture, onload, function () { if (onerror) onerror('not found', url); });
        });
    }

    // ----------------------------------------------------------------------------------------------------- the world
    // the effect's world (Effekseer, left-handed as in the C++) from GameMaker's: see to_world in GMEffekseer_native.cpp
    function to_world(x, y, z) { return mode === 1 ? [x, y, z] : [x / ppu, -y / ppu, -z / ppu]; }
    // and then mirrored in z for the right-handed web runtime: M' = S M S, S = diag(1, 1, -1)
    function place(r) {
        if (!r.h || !r.h.exists) return;
        var m = [[1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 0, 0]], i, j;
        if (r.matrix) {
            var d = mode === 1 ? [1, 1, 1] : [ppu, -ppu, -ppu];
            for (i = 0; i < 3; i++) for (j = 0; j < 3; j++) m[i][j] = d[i] * r.m[i * 4 + j] / d[j];
            for (j = 0; j < 3; j++) m[3][j] = r.m[12 + j] / d[j];
        } else {
            // Scaling * RotationXYZ * Translation, as Effekseer::Matrix43 makes them
            var sx = Math.sin(r.rx * RAD), cx = Math.cos(r.rx * RAD), sy = Math.sin(r.ry * RAD), cy = Math.cos(r.ry * RAD), sz = Math.sin(r.rz * RAD), cz = Math.cos(r.rz * RAD);
            var rot = [[cy * cz, cy * sz, -sy], [sx * sy * -sz + cx * -sz, sx * sy * sz + cx * cz, sx * cy], [cx * sy * cz + sx * sz, cx * sy * sz - sx * cz, cx * cy]];
            var s = [r.sx, r.sy, r.sz];
            for (i = 0; i < 3; i++) for (j = 0; j < 3; j++) m[i][j] = s[i] * rot[i][j];
            m[3] = to_world(r.x, r.y, r.z);
        }
        var f = new Float32Array(16), mirror = [1, 1, -1];
        for (i = 0; i < 3; i++) for (j = 0; j < 3; j++) f[i * 4 + j] = mirror[i] * m[i][j] * mirror[j];
        for (j = 0; j < 3; j++) f[12 + j] = m[3][j] * mirror[j];
        f[15] = 1;
        r.h.setMatrix(f);
    }

    // -------------------------------------------------------------------------------------------------------- starting
    api.__effekseer_set_listener = function (b) { listener = new Uint8Array(b.slice(0, 8)); return OK; };
    api.__effekseer_set_graphics = function () { return OK; };
    api.__effekseer_init = function (instances, sq, folder) {
        if (!(instances >= 16 && instances <= 1000000 && sq >= 16 && sq <= 1000000)) return fail(INVALID_ARGUMENT, 'max_instances and max_squares go from 16 to 1000000');
        if (state > 0) return OK;
        if (typeof WebAssembly === 'undefined') { state = -1; return fail(NOT_SUPPORTED, 'this browser has no WebAssembly'); }
        max_instances = instances;
        squares = sq;
        folder = folder ? new URL(folder.replace(/\/?$/, '/'), document.baseURI).href : home;
        state = 1;
        mode = 0;
        ppu = 32;
        var mine = ++turn;
        script(folder + 'effekseer.min.js').then(function () { return wasm(folder + 'effekseer.wasm'); })
            .then(function () { begin(mine); }).catch(function (e) { broken(e, mine); });
        return OK;
    };
    api.effekseer_shutdown = function () {
        if (state === 0) return OK;
        turn++;
        if (ctx) {
            try {
                ctx.stopAll();
                for (var id in effects) if (effects[id].ref) ctx.releaseEffect(effects[id].ref);
                window.effekseer.releaseContext(ctx);
            } catch (e) { /* already gone */ }
        }
        effects = {};
        handles = {};
        ctx = null;
        state = 0;
        return OK;
    };
    api.effekseer_is_ready = function () { return state === 2 ? 1 : 0; };
    api.effekseer_get_version = function () { return '1.0.0'; };
    api.effekseer_get_runtime_version = function () { return '1.80.8'; };
    api.effekseer_get_renderer = function () {
        if (!gl || state !== 2) return '';
        return (typeof WebGL2RenderingContext !== 'undefined' && gl instanceof WebGL2RenderingContext ? 'WebGL 2' : 'WebGL') + ' (Effekseer\'s web runtime)';
    };
    api.effekseer_last_error = function () { return error; };

    // --------------------------------------------------------------------------------------------------------- effects
    // The web runtime fetches the files an effect names by itself: nothing to give it from GML
    api.__effekseer_file_put = function () { queued.shift(); return OK; };
    api.__effekseer_file_clear = function () { return OK; };
    function looks_like_effect(b) {
        return b.length >= 8 && (b[0] === 83 && b[1] === 75 && b[2] === 70 && b[3] === 69 || b[0] === 69 && b[1] === 70 && b[2] === 75 && b[3] === 69);
    }
    api.__effekseer_effect_needs = function (ab) {
        var r = reader(ab), b = bytes(queued.shift(), r.s32(), r.s32());
        if (b && !looks_like_effect(b)) fail(INVALID_DATA, 'not an Effekseer effect (.efkefc or .efk)');
        return '[]';
    };
    function open(id) {
        var e = effects[id], mine = turn, settled = false;
        var info = { textures: [], normal_textures: [], distortion_textures: [], models: [], materials: [], sounds: [], curves: [] };
        var base = new URL(e.folder ? e.folder + '/' : '', home).href, rel = {};
        e.info = info;
        var done = function () {
            if (settled || mine !== turn || effects[id] !== e) return;
            settled = true;
            e.state = 2;
            tell(TOLD_EFFECT, id, '', '');
        };
        // a missing picture doesn't stop the effect: as in the C++, it plays without it
        var missing = function (why, path) { console.warn('GMEffekseer: ' + (why || 'not found') + ': ' + path); };
        loading = { info: info, rel: rel };
        try {
            e.ref = ctx.loadEffect(e.bytes.buffer, e.scale, done, missing, function (path) {
                var u = new URL(path, base).href;
                rel[u] = path;
                return u;
            });
        } catch (x) { e.ref = null; }
        loading = null;
        e.bytes = null;
        if (!e.ref || !e.ref.nativeptr) {
            e.state = 3;
            settled = true;
            fail(INVALID_DATA, 'the effect is damaged, or of a newer Effekseer than 1.80.8');
            tell(TOLD_EFFECT, id, error, '');
            return;
        }
        // files that are never found: the effect is ready after a while anyway, so that nobody waits for ever
        setTimeout(function () {
            if (settled || effects[id] !== e) return;
            settled = true;
            e.state = 2;
            tell(TOLD_EFFECT, id, '', '');
        }, 10000);
    }
    api.__effekseer_effect_open = function (ab) {
        var r = reader(ab), off = r.s32(), size = r.s32(), b = bytes(queued.shift(), off, size), folder = r.text(), scale = r.f64();
        if (state <= 0) { not_ready(); return 0; }
        if (!b) return 0;
        if (!looks_like_effect(b)) { fail(INVALID_DATA, 'not an Effekseer effect (.efkefc or .efk)'); return 0; }
        if (!(scale > 0 && scale < 1e6)) { fail(INVALID_ARGUMENT, 'the scale must be above 0'); return 0; }
        var id = ++next_effect;
        effects[id] = { state: 1, bytes: b, ref: null, folder: folder.replace(/\\/g, '/').replace(/\/+$/, ''), scale: scale, info: null };
        if (state === 2) open(id);
        // a damaged effect: 0 at once, as in the C++
        if (effects[id].state === 3) { delete effects[id]; told.pop(); return 0; }
        return id;
    };
    api.effekseer_effect_destroy = function (id) {
        var e = effects[id];
        if (!e) return fail(INVALID_HANDLE, 'there is no effect ' + id);
        for (var h in handles) if (handles[h].effect === id) { try { handles[h].h.stop(); } catch (x) { /* gone */ } delete handles[h]; }
        if (e.ref && ctx) ctx.releaseEffect(e.ref);
        delete effects[id];
        return OK;
    };
    api.effekseer_effect_get_state = function (id) { return effects[id] ? effects[id].state : 0; };
    api.__effekseer_effect_describe = function (id) {
        var e = effects[id];
        if (!e) return '{}';
        var o = {}, i = e.info || {}, k = ['textures', 'normal_textures', 'distortion_textures', 'models', 'materials', 'sounds', 'curves'];
        for (var n = 0; n < k.length; n++) o[k[n]] = i[k[n]] || [];
        o.folder = e.folder;
        o.scale = e.scale;
        return JSON.stringify(o);
    };

    // ----------------------------------------------------------------------------------------------------- the world
    api.effekseer_set_mode = function (m, p) {
        if (m !== 0 && m !== 1) return fail(INVALID_ARGUMENT, 'the mode is EffekseerMode.Mode2D or EffekseerMode.Mode3D');
        if (!(p > 0 && p < 1e6)) return fail(INVALID_ARGUMENT, 'pixels_per_unit must be above 0');
        mode = m;
        ppu = p;
        for (var h in handles) place(handles[h]);
        return OK;
    };
    api.effekseer_update = function (frames) {
        if (!ready()) return not_ready();
        if (!(frames >= 0 && frames <= 600)) return fail(INVALID_ARGUMENT, 'frames go from 0 to 600');
        ctx.update(frames);   // 0 too: it takes what was hidden or shown
        for (var id in handles) if (!handles[id].h.exists) { delete handles[id]; tell(TOLD_END, +id, '', ''); }
        return OK;
    };
    api.effekseer_get_total_instance_count = function () { return ready() ? Math.max(0, max_instances - ctx.getRestInstancesCount()) : 0; };

    // --------------------------------------------------------------------------------------------------------- handles
    function handle(id) {
        var r = handles[id];
        if (r && !r.h.exists) { delete handles[id]; tell(TOLD_END, id, '', ''); r = null; }
        if (!r) { if (ready()) fail(INVALID_HANDLE, 'there is no handle ' + id); else not_ready(); }
        return r || null;
    }
    function no_handle() { return ready() ? INVALID_HANDLE : NOT_READY; }
    function three(x, y, z) { return finite(x) && finite(y) && finite(z); }
    api.effekseer_play = function (id, x, y, z) {
        if (!ready()) { not_ready(); return 0; }
        var e = effects[id];
        if (!e) { fail(INVALID_HANDLE, 'there is no effect ' + id); return 0; }
        if (e.state !== 2 || !e.ref) { fail(NOT_READY, 'the effect is still loading'); return 0; }
        if (!three(x, y, z)) { fail(INVALID_ARGUMENT, 'the place is not a number'); return 0; }
        var w = to_world(x, y, z), h = ctx.play(e.ref, w[0], w[1], -w[2]);
        if (!h || !(h.native >= 0) || !h.exists) { fail(FULL, 'too many particles play at once (effekseer_init\'s max_instances)'); return 0; }
        var mine = ++next_handle;
        handles[mine] = { h: h, effect: id, x: x, y: y, z: z, rx: 0, ry: 0, rz: 0, sx: 1, sy: 1, sz: 1, matrix: false, m: null,
                          speed: 1, paused: false, shown: true, layer: 0 };
        place(handles[mine]);
        return mine;
    };
    api.effekseer_stop = function (id) { var r = handle(id); if (!r) return no_handle(); r.h.stop(); return OK; };
    api.effekseer_stop_emitting = function (id) { var r = handle(id); if (!r) return no_handle(); r.h.stopRoot(); return OK; };
    api.effekseer_stop_all = function () { if (!ready()) return not_ready(); ctx.stopAll(); return OK; };
    api.effekseer_exists = function (id) { var r = handles[id]; return r && r.h.exists ? 1 : 0; };
    api.effekseer_set_paused = function (id, p) { var r = handle(id); if (!r) return no_handle(); r.paused = !!p; r.h.setPaused(r.paused); return OK; };
    api.effekseer_get_paused = function (id) { var r = handles[id]; return r && r.paused ? 1 : 0; };
    api.effekseer_set_paused_all = function (p) {
        if (!ready()) return not_ready();
        for (var id in handles) { handles[id].paused = !!p; handles[id].h.setPaused(!!p); }
        return OK;
    };
    api.effekseer_set_shown = function (id, s) { var r = handle(id); if (!r) return no_handle(); r.shown = !!s; r.h.setShown(r.shown); return OK; };
    api.effekseer_get_shown = function (id) { var r = handles[id]; return r && r.shown ? 1 : 0; };
    api.effekseer_set_position = function (id, x, y, z) {
        var r = handle(id);
        if (!r) return no_handle();
        if (!three(x, y, z)) return fail(INVALID_ARGUMENT, 'a value is not a number');
        r.x = x; r.y = y; r.z = z;
        if (r.matrix) { r.m[12] = x; r.m[13] = y; r.m[14] = z; }
        place(r);
        return OK;
    };
    api.effekseer_get_position = function (id, axis) {
        var r = handles[id];
        if (!r) return 0;
        return axis === 0 ? r.x : axis === 1 ? r.y : axis === 2 ? r.z : 0;
    };
    api.effekseer_set_rotation = function (id, x, y, z) {
        var r = handle(id);
        if (!r) return no_handle();
        if (!three(x, y, z)) return fail(INVALID_ARGUMENT, 'a value is not a number');
        r.rx = x; r.ry = y; r.rz = z; r.matrix = false;
        place(r);
        return OK;
    };
    api.effekseer_set_scale = function (id, x, y, z) {
        var r = handle(id);
        if (!r) return no_handle();
        if (!three(x, y, z)) return fail(INVALID_ARGUMENT, 'a value is not a number');
        r.sx = x; r.sy = y; r.sz = z; r.matrix = false;
        place(r);
        return OK;
    };
    api.__effekseer_set_matrix = function (ab) {
        var id = new DataView(ab).getInt32(0, true), m = f32s(queued.shift(), 16), i;
        if (!m) return fail(INVALID_ARGUMENT, 'a matrix has 16 numbers');
        for (i = 0; i < 16; i++) if (!isFinite(m[i])) return fail(INVALID_ARGUMENT, 'a value of the matrix is not a number');
        var r = handle(id);
        if (!r) return no_handle();
        r.m = Array.prototype.slice.call(m);
        r.matrix = true;
        r.x = m[12]; r.y = m[13]; r.z = m[14];
        place(r);
        return OK;
    };
    api.effekseer_set_target = function (id, x, y, z) {
        var r = handle(id);
        if (!r) return no_handle();
        if (!three(x, y, z)) return fail(INVALID_ARGUMENT, 'a value is not a number');
        var w = to_world(x, y, z);
        r.h.setTargetLocation(w[0], w[1], -w[2]);
        return OK;
    };
    api.effekseer_set_color = function (id, c, a) {
        var r = handle(id);
        if (!r) return no_handle();
        a = Math.round(Math.min(Math.max(finite(a) ? a : 1, 0), 1) * 255);
        // GameMaker's colours are 0xBBGGRR
        r.h.setAllColor(c & 255, c >> 8 & 255, c >> 16 & 255, a);
        return OK;
    };
    api.effekseer_set_speed = function (id, s) {
        var r = handle(id);
        if (!r) return no_handle();
        if (!(s >= 0 && s <= 1000)) return fail(INVALID_ARGUMENT, 'speed goes from 0 to 1000');
        r.speed = s;
        r.h.setSpeed(s);
        return OK;
    };
    api.effekseer_get_speed = function (id) { var r = handles[id]; return r ? r.speed : 0; };
    api.effekseer_set_dynamic_input = function (id, i, v) {
        var r = handle(id);
        if (!r) return no_handle();
        if (!(i >= 0 && i <= 3)) return fail(INVALID_ARGUMENT, 'index goes from 0 to 3');
        if (!finite(v)) return fail(INVALID_ARGUMENT, 'the value is not a number');
        r.h.setDynamicInput(i, v);
        return OK;
    };
    api.effekseer_get_dynamic_input = function (id, i) {
        var r = handles[id];
        if (!r || !(i >= 0 && i <= 3)) return 0;
        return r.h.getDynamicInput(i);
    };
    api.effekseer_send_trigger = function (id, i) {
        var r = handle(id);
        if (!r) return no_handle();
        if (!(i >= 0 && i <= 3)) return fail(INVALID_ARGUMENT, 'index goes from 0 to 3');
        r.h.sendTrigger(i);
        return OK;
    };
    api.effekseer_set_layer = function (id, l) {
        var r = handle(id);
        if (!r) return no_handle();
        if (!(l >= 0 && l <= 31)) return fail(INVALID_ARGUMENT, 'layer goes from 0 to 31');
        r.layer = l;
        return OK;
    };
    api.effekseer_set_frame = function (id, f) {
        var r = handle(id);
        if (!r) return no_handle();
        if (!(f >= 0 && f <= 1e6)) return fail(INVALID_ARGUMENT, 'frame goes from 0 to 1000000');
        r.h.setFrame(f);
        return OK;
    };
    api.effekseer_set_random_seed = function (id, s) { var r = handle(id); if (!r) return no_handle(); r.h.setRandomSeed(s | 0); return OK; };
    // the web runtime doesn't count the particles of one handle: 1 while it plays
    api.effekseer_get_instance_count = function (id) { var r = handles[id]; return r && r.h.exists ? 1 : 0; };

    // --------------------------------------------------------------------------------------------------------- drawing
    // flags: 1 the target is a surface (WebGL draws those upside down); 2 only get ready: GameMaker is about to draw what
    // it still has (see effekseer_draw in GMEffekseer_Tools), and its reading of a pixel is made to do nothing meanwhile
    var read_pixels = null;
    api.__effekseer_draw = function (ab) {
        var r = reader(ab), mat = f32s(queued.shift(), 32), mask = r.s32(), flags = r.s32(), i, j;
        if (!ready()) return not_ready();
        if (flags & 2) {
            if (!read_pixels) { read_pixels = gl.readPixels; gl.readPixels = function () {}; }
            return OK;
        }
        if (read_pixels) { gl.readPixels = read_pixels; read_pixels = null; }
        if (!mat) return fail(INVALID_ARGUMENT, 'the matrices need 32 numbers');
        var view = new Float32Array(16), proj = new Float32Array(16);
        for (i = 0; i < 16; i++) { view[i] = mat[i]; proj[i] = mat[16 + i]; }
        if (mode === 0) {
            // 2D: see __effekseer_draw in GMEffekseer_native.cpp
            for (j = 0; j < 4; j++) { view[4 + j] = -view[4 + j]; view[8 + j] = -view[8 + j]; }
            for (j = 0; j < 3; j++) view[12 + j] /= ppu;
            for (i = 0; i < 3; i++) for (j = 0; j < 4; j++) proj[i * 4 + j] *= ppu;
        }
        // the mirror in z of the right-handed web runtime: V' = S V
        for (j = 0; j < 4; j++) view[8 + j] = -view[8 + j];
        var flip = (flags & 1) !== 0;
        if (flip) for (i = 0; i < 4; i++) proj[i * 4 + 1] = -proj[i * 4 + 1];
        ctx.setProjectionMatrix(proj);
        ctx.setCameraMatrix(view);
        // layers: the handles that are not asked for are hidden while drawing
        var hidden = [];
        if ((mask | 0) !== -1) for (var id in handles) {
            var h = handles[id];
            if (h.shown && !((mask >>> h.layer) & 1)) { h.h.setShown(false); hidden.push(h); }
        }
        if (hidden.length) ctx.update(0);
        var face = gl.getParameter(gl.FRONT_FACE);
        if (flip) gl.frontFace(face === gl.CCW ? gl.CW : gl.CCW);
        try { ctx.draw(); } finally {
            gl.frontFace(face);
            for (i = 0; i < hidden.length; i++) hidden[i].h.setShown(true);
            if (hidden.length) ctx.update(0);
        }
        return OK;
    };

    // ------------------------------------------------------------------------------------------------ extgen's plumbing
    api.GMEffekseer_queue_buffer = function (ab, size) { queued.push({ ab: ab, size: size }); return 1; };
    api.GMEffekseer_invocation_handler = function (ab, size) {
        if (!told.length) return 0;
        var n = Math.min(told.length, 65535), total = 3, i;
        for (i = 0; i < n; i++) total += told[i].length;
        if (total > size) return -total;   // a larger buffer, please
        var u = new Uint8Array(ab), at = 3;
        u[0] = TAG_ARRAY;
        u[1] = n & 255;
        u[2] = n >> 8;
        for (i = 0; i < n; i++) { u.set(told[i], at); at += told[i].length; }
        told.splice(0, n);
        return total;
    };

    // Calls api[name]. No JavaScript error may stop the game
    return function (name, args) {
        var a = Array.prototype.slice.call(args);
        for (var i = 0; i < a.length; i++) if (typeof a[i] !== 'number' && typeof a[i] !== 'string' && !(a[i] instanceof ArrayBuffer)) a[i] = a[i] === undefined || a[i] === null ? '' : num(a[i]);
        try { return api[name].apply(api, a); } catch (e) {
            error = 'Effekseer\'s web runtime: ' + (e && e.message || e);
            console.error('GMEffekseer: ' + name + ': ' + error);
            return /version|renderer|last_error|describe|needs/.test(name) ? '' : /_open|_play|exists|_get|count/.test(name) ? 0 : GRAPHICS;
        }
    };
})();

// One function for each export of the C++ (made by tools/web/make_exports.py)
function __EXT_NATIVE__GMEffekseer_invocation_handler() { return GMEffekseer_web('GMEffekseer_invocation_handler', arguments); }
function __EXT_NATIVE__GMEffekseer_queue_buffer() { return GMEffekseer_web('GMEffekseer_queue_buffer', arguments); }
function __EXT_NATIVE____effekseer_set_listener() { return GMEffekseer_web('__effekseer_set_listener', arguments); }
function __EXT_NATIVE____effekseer_set_graphics() { return GMEffekseer_web('__effekseer_set_graphics', arguments); }
function __EXT_NATIVE____effekseer_init() { return GMEffekseer_web('__effekseer_init', arguments); }
function __EXT_NATIVE__effekseer_shutdown() { return GMEffekseer_web('effekseer_shutdown', arguments); }
function __EXT_NATIVE__effekseer_is_ready() { return GMEffekseer_web('effekseer_is_ready', arguments); }
function __EXT_NATIVE__effekseer_get_version() { return GMEffekseer_web('effekseer_get_version', arguments); }
function __EXT_NATIVE__effekseer_get_runtime_version() { return GMEffekseer_web('effekseer_get_runtime_version', arguments); }
function __EXT_NATIVE__effekseer_get_renderer() { return GMEffekseer_web('effekseer_get_renderer', arguments); }
function __EXT_NATIVE__effekseer_last_error() { return GMEffekseer_web('effekseer_last_error', arguments); }
function __EXT_NATIVE____effekseer_file_put() { return GMEffekseer_web('__effekseer_file_put', arguments); }
function __EXT_NATIVE____effekseer_file_clear() { return GMEffekseer_web('__effekseer_file_clear', arguments); }
function __EXT_NATIVE____effekseer_effect_needs() { return GMEffekseer_web('__effekseer_effect_needs', arguments); }
function __EXT_NATIVE____effekseer_effect_open() { return GMEffekseer_web('__effekseer_effect_open', arguments); }
function __EXT_NATIVE__effekseer_effect_destroy() { return GMEffekseer_web('effekseer_effect_destroy', arguments); }
function __EXT_NATIVE__effekseer_effect_get_state() { return GMEffekseer_web('effekseer_effect_get_state', arguments); }
function __EXT_NATIVE____effekseer_effect_describe() { return GMEffekseer_web('__effekseer_effect_describe', arguments); }
function __EXT_NATIVE__effekseer_set_mode() { return GMEffekseer_web('effekseer_set_mode', arguments); }
function __EXT_NATIVE__effekseer_update() { return GMEffekseer_web('effekseer_update', arguments); }
function __EXT_NATIVE__effekseer_get_total_instance_count() { return GMEffekseer_web('effekseer_get_total_instance_count', arguments); }
function __EXT_NATIVE__effekseer_play() { return GMEffekseer_web('effekseer_play', arguments); }
function __EXT_NATIVE__effekseer_stop() { return GMEffekseer_web('effekseer_stop', arguments); }
function __EXT_NATIVE__effekseer_stop_emitting() { return GMEffekseer_web('effekseer_stop_emitting', arguments); }
function __EXT_NATIVE__effekseer_stop_all() { return GMEffekseer_web('effekseer_stop_all', arguments); }
function __EXT_NATIVE__effekseer_exists() { return GMEffekseer_web('effekseer_exists', arguments); }
function __EXT_NATIVE__effekseer_set_paused() { return GMEffekseer_web('effekseer_set_paused', arguments); }
function __EXT_NATIVE__effekseer_get_paused() { return GMEffekseer_web('effekseer_get_paused', arguments); }
function __EXT_NATIVE__effekseer_set_paused_all() { return GMEffekseer_web('effekseer_set_paused_all', arguments); }
function __EXT_NATIVE__effekseer_set_shown() { return GMEffekseer_web('effekseer_set_shown', arguments); }
function __EXT_NATIVE__effekseer_get_shown() { return GMEffekseer_web('effekseer_get_shown', arguments); }
function __EXT_NATIVE__effekseer_set_position() { return GMEffekseer_web('effekseer_set_position', arguments); }
function __EXT_NATIVE__effekseer_get_position() { return GMEffekseer_web('effekseer_get_position', arguments); }
function __EXT_NATIVE__effekseer_set_rotation() { return GMEffekseer_web('effekseer_set_rotation', arguments); }
function __EXT_NATIVE__effekseer_set_scale() { return GMEffekseer_web('effekseer_set_scale', arguments); }
function __EXT_NATIVE____effekseer_set_matrix() { return GMEffekseer_web('__effekseer_set_matrix', arguments); }
function __EXT_NATIVE__effekseer_set_target() { return GMEffekseer_web('effekseer_set_target', arguments); }
function __EXT_NATIVE__effekseer_set_color() { return GMEffekseer_web('effekseer_set_color', arguments); }
function __EXT_NATIVE__effekseer_set_speed() { return GMEffekseer_web('effekseer_set_speed', arguments); }
function __EXT_NATIVE__effekseer_get_speed() { return GMEffekseer_web('effekseer_get_speed', arguments); }
function __EXT_NATIVE__effekseer_set_dynamic_input() { return GMEffekseer_web('effekseer_set_dynamic_input', arguments); }
function __EXT_NATIVE__effekseer_get_dynamic_input() { return GMEffekseer_web('effekseer_get_dynamic_input', arguments); }
function __EXT_NATIVE__effekseer_send_trigger() { return GMEffekseer_web('effekseer_send_trigger', arguments); }
function __EXT_NATIVE__effekseer_set_layer() { return GMEffekseer_web('effekseer_set_layer', arguments); }
function __EXT_NATIVE__effekseer_set_frame() { return GMEffekseer_web('effekseer_set_frame', arguments); }
function __EXT_NATIVE__effekseer_set_random_seed() { return GMEffekseer_web('effekseer_set_random_seed', arguments); }
function __EXT_NATIVE__effekseer_get_instance_count() { return GMEffekseer_web('effekseer_get_instance_count', arguments); }
function __EXT_NATIVE____effekseer_draw() { return GMEffekseer_web('__effekseer_draw', arguments); }
