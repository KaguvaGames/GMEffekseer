{
  "$GMExtension": "",
  "%Name": "GMEffekseer",
  "androidactivityinject": null,
  "androidclassname": "GMEffekseer",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "Kaguva Games",
  "classname": "GMEffekseer",
  "copyToTargets": -1,
  "description": "Plays particle effects made with Effekseer (.efkefc). Not made or endorsed by the Effekseer project",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMEffekseer.ext",
      "final": "",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "____effekseer_set_listener",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____effekseer_set_listener",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____effekseer_set_listener",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____effekseer_set_graphics",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____effekseer_set_graphics",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____effekseer_set_graphics",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__effekseer_init",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} max_instances\n@param {Real} max_squares\n@param {String} folder\n@returns {Real}",
          "externalName": "__EXT_NATIVE____effekseer_init",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__effekseer_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__effekseer_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_runtime_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__effekseer_get_runtime_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_runtime_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_renderer",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__effekseer_get_renderer",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_renderer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__effekseer_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____effekseer_file_put",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____effekseer_file_put",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____effekseer_file_put",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__effekseer_file_clear",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____effekseer_file_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__effekseer_file_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____effekseer_effect_needs",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE____effekseer_effect_needs",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____effekseer_effect_needs",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____effekseer_effect_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____effekseer_effect_open",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____effekseer_effect_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_effect_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} effect\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_effect_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_effect_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_effect_get_state",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} effect\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_effect_get_state",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_effect_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__effekseer_effect_describe",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} effect\n@returns {String}",
          "externalName": "__EXT_NATIVE____effekseer_effect_describe",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__effekseer_effect_describe",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_mode",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mode\n@param {Real} pixels_per_unit\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_mode",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_mode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_update",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} frames\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_update",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_total_instance_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_get_total_instance_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_total_instance_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_play",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} effect\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_play",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_play",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_stop",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_stop_emitting",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_stop_emitting",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_stop_emitting",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_stop_all",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_stop_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_stop_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_paused",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} paused\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_paused",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_paused",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_paused",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_get_paused",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_paused",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_paused_all",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} paused\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_paused_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_paused_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_shown",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} shown\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_shown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_shown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_shown",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_get_shown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_shown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_position",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_position",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_position",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} axis\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_get_position",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_rotation",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_rotation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_rotation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_scale",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_scale",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_scale",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____effekseer_set_matrix",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____effekseer_set_matrix",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____effekseer_set_matrix",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_target",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_target",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_target",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_color",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} color\n@param {Real} alpha\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_color",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_color",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_speed",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} speed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_speed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_speed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_speed",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_get_speed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_speed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_dynamic_input",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} index\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_dynamic_input",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_dynamic_input",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_dynamic_input",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_get_dynamic_input",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_dynamic_input",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_send_trigger",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_send_trigger",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_send_trigger",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_layer",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} layer\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_layer",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_layer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_frame",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} frame\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_frame",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_frame",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_set_random_seed",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} seed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_set_random_seed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_set_random_seed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "effekseer_get_instance_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__effekseer_get_instance_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "effekseer_get_instance_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____effekseer_draw",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____effekseer_draw",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____effekseer_draw",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMEffekseer_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMEffekseer_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMEffekseer_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMEffekseer_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMEffekseer_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMEffekseer_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMEffekseer.js",
          "name": "GMEffekseer.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMEffekseer.dll",
          "name": "GMEffekseer.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMEffekseer.dylib",
          "name": "libGMEffekseer.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMEffekseer.so",
          "name": "libGMEffekseer.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "OpenGLES.framework",
      "embed": 0,
      "name": "OpenGLES.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "QuartzCore.framework",
      "embed": 0,
      "name": "QuartzCore.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMEffekseer.xcframework",
      "embed": 0,
      "name": "GMEffekseer.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMEffekseer",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMEffekseer",
    "path": "folders/GMEffekseer.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}