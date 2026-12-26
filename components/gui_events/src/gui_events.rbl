import text
import bytes

module gui_events
  export is_finite_number
  export sanitize_float
  export utf8_decode_at
  export sanitize_whole
  export sanitize_rect
  export make_rect
  export rect_is_empty
  export rect_contains
  export rect_contains_point
  export rect_intersects
  export intersect_rects
  export clip_rect
  export inset_rect
  export inset_rect_xy
  export offset_rect
  export union_rect
  export sanitize_modifiers
  export pointer_event
  export pointer_event_with
  export key_event
  export key_event_with
  export normalize_event
  export sanitize_event
  export is_pointer_type
  export is_key_type
  export is_pointer_event
  export is_key_event
  export event_has_modifier
  export make_node
  export handler
  export handler_with
  export add_child
  export add_handler
  export node_id
  export node_rect
  export node_children
  export node_handlers
  export sanitize_node
  export hit_test
  export hit_test_point
  export hit_test_all
  export tree_find_path
  export find_path
  export node_by_id
  export path_ids
  export tree_depth
  export dispatch
  export dispatch_to
  export dispatch_at
  export dispatch_pointer
  export dispatch_key
  export dispatch_many
  export event_with_target
  export tui_event_line
  export render_tui_dispatch
  export render_tui_dispatch_many
  export sanitize_overlay_layout
  export render_rbos_fb
  export fb_frame
  export render_wasm
  export wasm_frame
  export wasm_commands
  export wasm_event_stream

  // ---------------------------------------------------------------------------
  // Finite number and rectangle geometry helpers
  // ---------------------------------------------------------------------------

  to max_coord()
    give 1000000
  end

  to max_extent()
    give 1000000
  end

  to max_tree_depth()
    give 64
  end

  to max_hit_visits()
    give 200000
  end

  to max_batch_events()
    give 4096
  end

  to max_batch_deliveries()
    give 4096
  end

  to max_batch_work()
    give 65536
  end

  to max_hit_work()
    give 8000000
  end

  to max_dispatch_work()
    give 2000000
  end

  to max_dispatch_depth()
    give 8
  end

  let runtime_guard = {depth: 0, work: 0, last_work: 0, scan_work: 0}
  let run_handlers_snapshot_stack = []
  let build_dispatch_snapshot_stack = []
  let build_overlay_snapshot_stack = []
  let build_dispatch_result_wrapper_stack = []
  let dispatch_budget_frames = []
  let dispatch_many_frames = []
  let wasm_event_stream_frames = []

  to guard_charge(ge_guard_charge_amount)
    if runtime_guard.depth > 0 then
      set runtime_guard.work to runtime_guard.work + ge_guard_charge_amount
    end
    set runtime_guard.scan_work to runtime_guard.scan_work + ge_guard_charge_amount
  end

  to guard_charge_text(ge_guard_charge_text_value)
    if not (is_text(ge_guard_charge_text_value)) then
      give 0
    end
    let ge_guard_charge_text_n = text.length(ge_guard_charge_text_value)
    if ge_guard_charge_text_n <= 0 then
      give 0
    end
    if ge_guard_charge_text_n > max_clamp_scan_codepoints() then
      set ge_guard_charge_text_n to max_clamp_scan_codepoints()
    end
    let ge_guard_charge_text_cost = 1
    if ge_guard_charge_text_n > max_token_length() then
      set ge_guard_charge_text_cost to ge_guard_charge_text_n
    end
    guard_charge(ge_guard_charge_text_cost)
    give ge_guard_charge_text_cost
  end

  to guard_work_exhausted()
    if runtime_guard.depth > 0 and runtime_guard.work >= max_dispatch_work() then
      give yes
    end
    give no
  end

  to max_modifier_tokens()
    give 64
  end

  to max_color_length()
    give 10
  end

  to max_handlers_per_node()
    give 256
  end

  to max_deliveries_per_dispatch()
    give 4096
  end

  to max_wasm_commands_per_dispatch()
    give max_deliveries_per_dispatch() + 2
  end

  to max_wasm_stream_commands()
    give 8192
  end

  to max_hit_results()
    give 1024
  end

  to max_text_length()
    give 256
  end

  to max_token_length()
    give 64
  end

  to max_tui_render_deliveries()
    give 256
  end

  to max_tui_line_length()
    give 512
  end

  to max_tui_dispatch_chars()
    give 8192
  end

  to max_tui_batch_chars()
    give 65536
  end

  to max_finite_number()
    give 1.7976931348623157e308
  end

  to max_children_per_node()
    give 16384
  end

  to max_text_codepoints_per_grapheme()
    give 8
  end

  to max_text_bytes_per_grapheme()
    give 32
  end

  to max_clamp_scan_codepoints()
    give max_text_length() * 16
  end

  to is_finite_number(ge_is_finite_number_value)
    if not (is_number(ge_is_finite_number_value)) then
      give no
    end
    if ge_is_finite_number_value != ge_is_finite_number_value then
      give no
    end
    let ge_is_finite_number_span = ge_is_finite_number_value - ge_is_finite_number_value
    if ge_is_finite_number_span != ge_is_finite_number_span or ge_is_finite_number_span != 0 then
      give no
    end
    if ge_is_finite_number_value < 0 - max_finite_number() then
      give no
    end
    if ge_is_finite_number_value > max_finite_number() then
      give no
    end
    give yes
  end

  to cap_text_codepoints(ge_cap_text_codepoints_value, ge_cap_text_codepoints_grapheme_limit)
    let ge_cap_text_codepoints_out = ge_cap_text_codepoints_value
    if not (is_text(ge_cap_text_codepoints_out)) then
      give ""
    end
    let ge_cap_text_codepoints_lim = ge_cap_text_codepoints_grapheme_limit
    if not (is_finite_number(ge_cap_text_codepoints_lim)) then
      set ge_cap_text_codepoints_lim to 0
    end
    set ge_cap_text_codepoints_lim to floor(ge_cap_text_codepoints_lim)
    if ge_cap_text_codepoints_lim < 0 then
      set ge_cap_text_codepoints_lim to 0
    end
    if ge_cap_text_codepoints_lim == 0 then
      give ""
    end
    if ge_cap_text_codepoints_lim > max_clamp_scan_codepoints() then
      set ge_cap_text_codepoints_lim to max_clamp_scan_codepoints()
    end
    let ge_cap_text_codepoints_cp_budget = ge_cap_text_codepoints_lim * max_text_codepoints_per_grapheme()
    let ge_cap_text_codepoints_total = text.length(ge_cap_text_codepoints_out)
    if ge_cap_text_codepoints_total > ge_cap_text_codepoints_cp_budget then
      set ge_cap_text_codepoints_out to text.slice(ge_cap_text_codepoints_out, 0, ge_cap_text_codepoints_cp_budget)
    end
    give ge_cap_text_codepoints_out
  end

  to clamp_text_length(ge_clamp_text_length_value, ge_clamp_text_length_limit)
    if not (is_text(ge_clamp_text_length_value)) then
      give ""
    end
    let ge_clamp_text_length_limit_v = ge_clamp_text_length_limit
    if not (is_finite_number(ge_clamp_text_length_limit_v)) then
      set ge_clamp_text_length_limit_v to 0
    end
    set ge_clamp_text_length_limit_v to floor(ge_clamp_text_length_limit_v)
    if ge_clamp_text_length_limit_v < 0 then
      set ge_clamp_text_length_limit_v to 0
    end
    if ge_clamp_text_length_limit_v == 0 then
      give ""
    end
    let ge_clamp_text_length_total = text.length(ge_clamp_text_length_value)
    if ge_clamp_text_length_total <= 0 then
      give ""
    end
    let ge_clamp_text_length_scan = ge_clamp_text_length_total
    if ge_clamp_text_length_scan > max_clamp_scan_codepoints() then
      set ge_clamp_text_length_scan to max_clamp_scan_codepoints()
    end
    let ge_clamp_text_length_probe = text.slice(ge_clamp_text_length_value, 0, ge_clamp_text_length_scan)
    let ge_clamp_text_length_gs = text.graphemes(ge_clamp_text_length_probe)
    if length of ge_clamp_text_length_gs <= ge_clamp_text_length_limit_v then
      if ge_clamp_text_length_scan >= ge_clamp_text_length_total then
        give cap_text_codepoints(ge_clamp_text_length_value, ge_clamp_text_length_limit_v)
      end
      give cap_text_codepoints(join(ge_clamp_text_length_gs, ""), ge_clamp_text_length_limit_v)
    end
    give cap_text_codepoints(join(take(ge_clamp_text_length_gs, ge_clamp_text_length_limit_v), ""), ge_clamp_text_length_limit_v)
  end

  to utf8_decode_at(ge_utf8_decode_at_bytes, ge_utf8_decode_at_index)
    let ge_utf8_decode_at_invalid = {valid: no, cp: -1, step: 1}
    if not (is_list(ge_utf8_decode_at_bytes)) then
      give ge_utf8_decode_at_invalid
    end
    if not (is_finite_number(ge_utf8_decode_at_index)) then
      give ge_utf8_decode_at_invalid
    end
    if ge_utf8_decode_at_index != floor(ge_utf8_decode_at_index) then
      give ge_utf8_decode_at_invalid
    end
    let ge_utf8_decode_at_n = length of ge_utf8_decode_at_bytes
    if ge_utf8_decode_at_index < 0 or ge_utf8_decode_at_index >= ge_utf8_decode_at_n then
      give ge_utf8_decode_at_invalid
    end
    let ge_utf8_decode_at_b0 = ge_utf8_decode_at_bytes[ge_utf8_decode_at_index]
    if not (is_number(ge_utf8_decode_at_b0)) or ge_utf8_decode_at_b0 != ge_utf8_decode_at_b0 or ge_utf8_decode_at_b0 < 0 - 128 or ge_utf8_decode_at_b0 > 255 then
      give ge_utf8_decode_at_invalid
    end
    set ge_utf8_decode_at_b0 to floor(ge_utf8_decode_at_b0)
    if ge_utf8_decode_at_b0 < 0 then
      set ge_utf8_decode_at_b0 to ge_utf8_decode_at_b0 + 256
    end
    if ge_utf8_decode_at_b0 < 128 then
      give {valid: yes, cp: ge_utf8_decode_at_b0, step: 1}
    end
    if ge_utf8_decode_at_b0 >= 194 and ge_utf8_decode_at_b0 <= 223 then
      if ge_utf8_decode_at_index + 1 >= ge_utf8_decode_at_n then
        give ge_utf8_decode_at_invalid
      end
      let ge_utf8_decode_at_b1 = ge_utf8_decode_at_bytes[ge_utf8_decode_at_index + 1]
      if not (is_number(ge_utf8_decode_at_b1)) or ge_utf8_decode_at_b1 != ge_utf8_decode_at_b1 or ge_utf8_decode_at_b1 < 0 - 128 or ge_utf8_decode_at_b1 > 255 then
        give ge_utf8_decode_at_invalid
      end
      set ge_utf8_decode_at_b1 to floor(ge_utf8_decode_at_b1)
      if ge_utf8_decode_at_b1 < 0 then
        set ge_utf8_decode_at_b1 to ge_utf8_decode_at_b1 + 256
      end
      if ge_utf8_decode_at_b1 < 128 or ge_utf8_decode_at_b1 > 191 then
        give ge_utf8_decode_at_invalid
      end
      let ge_utf8_decode_at_cp1 = (ge_utf8_decode_at_b0 - 192) * 64 + (ge_utf8_decode_at_b1 - 128)
      if ge_utf8_decode_at_cp1 < 128 then
        give ge_utf8_decode_at_invalid
      end
      give {valid: yes, cp: ge_utf8_decode_at_cp1, step: 2}
    end
    if ge_utf8_decode_at_b0 >= 224 and ge_utf8_decode_at_b0 <= 239 then
      if ge_utf8_decode_at_index + 2 >= ge_utf8_decode_at_n then
        give ge_utf8_decode_at_invalid
      end
      let ge_utf8_decode_at_b1 = ge_utf8_decode_at_bytes[ge_utf8_decode_at_index + 1]
      let ge_utf8_decode_at_b2 = ge_utf8_decode_at_bytes[ge_utf8_decode_at_index + 2]
      if not (is_number(ge_utf8_decode_at_b1)) or ge_utf8_decode_at_b1 != ge_utf8_decode_at_b1 or ge_utf8_decode_at_b1 < 0 - 128 or ge_utf8_decode_at_b1 > 255 or not (is_number(ge_utf8_decode_at_b2)) or ge_utf8_decode_at_b2 != ge_utf8_decode_at_b2 or ge_utf8_decode_at_b2 < 0 - 128 or ge_utf8_decode_at_b2 > 255 then
        give ge_utf8_decode_at_invalid
      end
      set ge_utf8_decode_at_b1 to floor(ge_utf8_decode_at_b1)
      set ge_utf8_decode_at_b2 to floor(ge_utf8_decode_at_b2)
      if ge_utf8_decode_at_b1 < 0 then
        set ge_utf8_decode_at_b1 to ge_utf8_decode_at_b1 + 256
      end
      if ge_utf8_decode_at_b2 < 0 then
        set ge_utf8_decode_at_b2 to ge_utf8_decode_at_b2 + 256
      end
      if ge_utf8_decode_at_b0 == 224 then
        if ge_utf8_decode_at_b1 < 160 or ge_utf8_decode_at_b1 > 191 then
          give ge_utf8_decode_at_invalid
        end
      else
        if ge_utf8_decode_at_b0 == 237 then
          if ge_utf8_decode_at_b1 < 128 or ge_utf8_decode_at_b1 > 159 then
            give ge_utf8_decode_at_invalid
          end
        else
          if ge_utf8_decode_at_b1 < 128 or ge_utf8_decode_at_b1 > 191 then
            give ge_utf8_decode_at_invalid
          end
        end
      end
      if ge_utf8_decode_at_b2 < 128 or ge_utf8_decode_at_b2 > 191 then
        give ge_utf8_decode_at_invalid
      end
      let ge_utf8_decode_at_cp3 = (ge_utf8_decode_at_b0 - 224) * 4096 + (ge_utf8_decode_at_b1 - 128) * 64 + (ge_utf8_decode_at_b2 - 128)
      if ge_utf8_decode_at_cp3 < 2048 or ge_utf8_decode_at_cp3 > 65535 then
        give ge_utf8_decode_at_invalid
      end
      if ge_utf8_decode_at_cp3 >= 55296 and ge_utf8_decode_at_cp3 <= 57343 then
        give ge_utf8_decode_at_invalid
      end
      give {valid: yes, cp: ge_utf8_decode_at_cp3, step: 3}
    end
    if ge_utf8_decode_at_b0 >= 240 and ge_utf8_decode_at_b0 <= 244 then
      if ge_utf8_decode_at_index + 3 >= ge_utf8_decode_at_n then
        give ge_utf8_decode_at_invalid
      end
      let ge_utf8_decode_at_b1 = ge_utf8_decode_at_bytes[ge_utf8_decode_at_index + 1]
      let ge_utf8_decode_at_b2 = ge_utf8_decode_at_bytes[ge_utf8_decode_at_index + 2]
      let ge_utf8_decode_at_b3 = ge_utf8_decode_at_bytes[ge_utf8_decode_at_index + 3]
      if not (is_number(ge_utf8_decode_at_b1)) or ge_utf8_decode_at_b1 != ge_utf8_decode_at_b1 or ge_utf8_decode_at_b1 < 0 - 128 or ge_utf8_decode_at_b1 > 255 or not (is_number(ge_utf8_decode_at_b2)) or ge_utf8_decode_at_b2 != ge_utf8_decode_at_b2 or ge_utf8_decode_at_b2 < 0 - 128 or ge_utf8_decode_at_b2 > 255 or not (is_number(ge_utf8_decode_at_b3)) or ge_utf8_decode_at_b3 != ge_utf8_decode_at_b3 or ge_utf8_decode_at_b3 < 0 - 128 or ge_utf8_decode_at_b3 > 255 then
        give ge_utf8_decode_at_invalid
      end
      set ge_utf8_decode_at_b1 to floor(ge_utf8_decode_at_b1)
      set ge_utf8_decode_at_b2 to floor(ge_utf8_decode_at_b2)
      set ge_utf8_decode_at_b3 to floor(ge_utf8_decode_at_b3)
      if ge_utf8_decode_at_b1 < 0 then
        set ge_utf8_decode_at_b1 to ge_utf8_decode_at_b1 + 256
      end
      if ge_utf8_decode_at_b2 < 0 then
        set ge_utf8_decode_at_b2 to ge_utf8_decode_at_b2 + 256
      end
      if ge_utf8_decode_at_b3 < 0 then
        set ge_utf8_decode_at_b3 to ge_utf8_decode_at_b3 + 256
      end
      if ge_utf8_decode_at_b0 == 240 then
        if ge_utf8_decode_at_b1 < 144 or ge_utf8_decode_at_b1 > 191 then
          give ge_utf8_decode_at_invalid
        end
      else
        if ge_utf8_decode_at_b0 == 244 then
          if ge_utf8_decode_at_b1 < 128 or ge_utf8_decode_at_b1 > 143 then
            give ge_utf8_decode_at_invalid
          end
        else
          if ge_utf8_decode_at_b1 < 128 or ge_utf8_decode_at_b1 > 191 then
            give ge_utf8_decode_at_invalid
          end
        end
      end
      if ge_utf8_decode_at_b2 < 128 or ge_utf8_decode_at_b2 > 191 then
        give ge_utf8_decode_at_invalid
      end
      if ge_utf8_decode_at_b3 < 128 or ge_utf8_decode_at_b3 > 191 then
        give ge_utf8_decode_at_invalid
      end
      let ge_utf8_decode_at_cp4 = (ge_utf8_decode_at_b0 - 240) * 262144 + (ge_utf8_decode_at_b1 - 128) * 4096 + (ge_utf8_decode_at_b2 - 128) * 64 + (ge_utf8_decode_at_b3 - 128)
      if ge_utf8_decode_at_cp4 < 65536 or ge_utf8_decode_at_cp4 > 1114111 then
        give ge_utf8_decode_at_invalid
      end
      give {valid: yes, cp: ge_utf8_decode_at_cp4, step: 4}
    end
    give ge_utf8_decode_at_invalid
  end

  to utf8_char_codepoint(ge_utf8_char_codepoint_ch)
    if not (is_text(ge_utf8_char_codepoint_ch)) then
      give -1
    end
    let ge_utf8_char_codepoint_b = bytes.from_text(ge_utf8_char_codepoint_ch)
    if not (is_list(ge_utf8_char_codepoint_b)) then
      give -1
    end
    let ge_utf8_char_codepoint_n = length of ge_utf8_char_codepoint_b
    if ge_utf8_char_codepoint_n == 0 then
      give -1
    end
    let ge_utf8_char_codepoint_dec = utf8_decode_at(ge_utf8_char_codepoint_b, 0)
    if ge_utf8_char_codepoint_dec.valid == no then
      give -1
    end
    if ge_utf8_char_codepoint_dec.step != ge_utf8_char_codepoint_n then
      give -1
    end
    give ge_utf8_char_codepoint_dec.cp
  end

  to forbidden_codepoint(ge_forbidden_codepoint_cp)
    if ge_forbidden_codepoint_cp < 0 then
      give yes
    end
    if ge_forbidden_codepoint_cp <= 31 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 127 and ge_forbidden_codepoint_cp <= 159 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 1536 and ge_forbidden_codepoint_cp <= 1541 then
      give yes
    end
    if ge_forbidden_codepoint_cp == 1757 or ge_forbidden_codepoint_cp == 1807 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 2192 and ge_forbidden_codepoint_cp <= 2193 then
      give yes
    end
    if ge_forbidden_codepoint_cp == 2274 then
      give yes
    end
    if ge_forbidden_codepoint_cp == 173 or ge_forbidden_codepoint_cp == 847 or ge_forbidden_codepoint_cp == 1564 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 6155 and ge_forbidden_codepoint_cp <= 6157 then
      give yes
    end
    if ge_forbidden_codepoint_cp == 6159 then
      give yes
    end
    if ge_forbidden_codepoint_cp == 4447 or ge_forbidden_codepoint_cp == 4448 or ge_forbidden_codepoint_cp == 6068 or ge_forbidden_codepoint_cp == 6069 or ge_forbidden_codepoint_cp == 6158 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 8203 and ge_forbidden_codepoint_cp <= 8207 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 8232 and ge_forbidden_codepoint_cp <= 8238 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 8288 and ge_forbidden_codepoint_cp <= 8303 then
      give yes
    end
    if ge_forbidden_codepoint_cp == 12644 or ge_forbidden_codepoint_cp == 65279 or ge_forbidden_codepoint_cp == 65440 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 65024 and ge_forbidden_codepoint_cp <= 65039 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 65529 and ge_forbidden_codepoint_cp <= 65531 then
      give yes
    end
    if ge_forbidden_codepoint_cp == 69821 or ge_forbidden_codepoint_cp == 69837 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 78896 and ge_forbidden_codepoint_cp <= 78911 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 113824 and ge_forbidden_codepoint_cp <= 113827 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 119155 and ge_forbidden_codepoint_cp <= 119162 then
      give yes
    end
    if ge_forbidden_codepoint_cp == 917505 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 917536 and ge_forbidden_codepoint_cp <= 917631 then
      give yes
    end
    if ge_forbidden_codepoint_cp >= 917760 and ge_forbidden_codepoint_cp <= 917999 then
      give yes
    end
    give no
  end

  to soft_invisible_codepoint(ge_soft_invisible_codepoint_cp)
    if ge_soft_invisible_codepoint_cp >= 1536 and ge_soft_invisible_codepoint_cp <= 1541 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp == 1757 or ge_soft_invisible_codepoint_cp == 1807 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp >= 2192 and ge_soft_invisible_codepoint_cp <= 2193 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp == 2274 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp == 173 or ge_soft_invisible_codepoint_cp == 847 or ge_soft_invisible_codepoint_cp == 1564 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp >= 6155 and ge_soft_invisible_codepoint_cp <= 6157 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp == 6159 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp == 4447 or ge_soft_invisible_codepoint_cp == 4448 or ge_soft_invisible_codepoint_cp == 6068 or ge_soft_invisible_codepoint_cp == 6069 or ge_soft_invisible_codepoint_cp == 6158 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp >= 8203 and ge_soft_invisible_codepoint_cp <= 8207 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp >= 8288 and ge_soft_invisible_codepoint_cp <= 8303 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp == 12644 or ge_soft_invisible_codepoint_cp == 65279 or ge_soft_invisible_codepoint_cp == 65440 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp >= 65024 and ge_soft_invisible_codepoint_cp <= 65039 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp >= 65529 and ge_soft_invisible_codepoint_cp <= 65531 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp == 69821 or ge_soft_invisible_codepoint_cp == 69837 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp >= 78896 and ge_soft_invisible_codepoint_cp <= 78911 then
      give yes
    end
    if ge_soft_invisible_codepoint_cp >= 113824 and ge_soft_invisible_codepoint_cp <= 113827 then
      give yes
    end
    give no
  end

  to combining_mark_codepoint(ge_combining_mark_codepoint_cp)
    if ge_combining_mark_codepoint_cp >= 768 and ge_combining_mark_codepoint_cp <= 879 then
      give yes
    end
    if ge_combining_mark_codepoint_cp >= 6832 and ge_combining_mark_codepoint_cp <= 6911 then
      give yes
    end
    if ge_combining_mark_codepoint_cp >= 7616 and ge_combining_mark_codepoint_cp <= 7679 then
      give yes
    end
    if ge_combining_mark_codepoint_cp >= 8400 and ge_combining_mark_codepoint_cp <= 8447 then
      give yes
    end
    if ge_combining_mark_codepoint_cp >= 65056 and ge_combining_mark_codepoint_cp <= 65071 then
      give yes
    end
    give no
  end

  to text_has_forbidden_codepoints(ge_text_has_forbidden_codepoints_value)
    if not (is_text(ge_text_has_forbidden_codepoints_value)) then
      give no
    end
    let ge_text_has_forbidden_codepoints_b = bytes.from_text(ge_text_has_forbidden_codepoints_value)
    if not (is_list(ge_text_has_forbidden_codepoints_b)) then
      give yes
    end
    let ge_text_has_forbidden_codepoints_n = length of ge_text_has_forbidden_codepoints_b
    let ge_text_has_forbidden_codepoints_ascii_fast = yes
    let ge_text_has_forbidden_codepoints_afi = 0
    while ge_text_has_forbidden_codepoints_afi < ge_text_has_forbidden_codepoints_n and ge_text_has_forbidden_codepoints_ascii_fast == yes
      let ge_text_has_forbidden_codepoints_ab = ge_text_has_forbidden_codepoints_b[ge_text_has_forbidden_codepoints_afi]
      if not (is_number(ge_text_has_forbidden_codepoints_ab)) or ge_text_has_forbidden_codepoints_ab < 32 or ge_text_has_forbidden_codepoints_ab > 126 then
        set ge_text_has_forbidden_codepoints_ascii_fast to no
      end
      set ge_text_has_forbidden_codepoints_afi to ge_text_has_forbidden_codepoints_afi + 1
    end
    if ge_text_has_forbidden_codepoints_ascii_fast == yes then
      give no
    end
    let ge_text_has_forbidden_codepoints_i = 0
    while ge_text_has_forbidden_codepoints_i < ge_text_has_forbidden_codepoints_n
      let ge_text_has_forbidden_codepoints_dec = utf8_decode_at(ge_text_has_forbidden_codepoints_b, ge_text_has_forbidden_codepoints_i)
      if ge_text_has_forbidden_codepoints_dec.valid == no then
        give yes
      end
      if forbidden_codepoint(ge_text_has_forbidden_codepoints_dec.cp) then
        give yes
      end
      set ge_text_has_forbidden_codepoints_i to ge_text_has_forbidden_codepoints_i + ge_text_has_forbidden_codepoints_dec.step
    end
    give no
  end

  to sanitize_text_value(ge_sanitize_text_value_value, ge_sanitize_text_value_limit)
    let ge_sanitize_text_value_s = clamp_text_length(ge_sanitize_text_value_value, ge_sanitize_text_value_limit)
    if text_has_forbidden_codepoints(ge_sanitize_text_value_s) == no then
      give ge_sanitize_text_value_s
    end
    let ge_sanitize_text_value_gs = text.graphemes(ge_sanitize_text_value_s)
    let ge_sanitize_text_value_out = []
    let ge_sanitize_text_value_i = 0
    let ge_sanitize_text_value_last_replacement = no
    let ge_sanitize_text_value_last_soft = no
    while ge_sanitize_text_value_i < length of ge_sanitize_text_value_gs
      let ge_sanitize_text_value_g = ge_sanitize_text_value_gs[ge_sanitize_text_value_i]
      let ge_sanitize_text_value_gb = bytes.from_text(ge_sanitize_text_value_g)
      if not (is_list(ge_sanitize_text_value_gb)) then
        set ge_sanitize_text_value_out to push(ge_sanitize_text_value_out, 32)
        set ge_sanitize_text_value_last_replacement to yes
        set ge_sanitize_text_value_last_soft to no
      else
        let ge_sanitize_text_value_gn = length of ge_sanitize_text_value_gb
        let ge_sanitize_text_value_only_combining = yes
        let ge_sanitize_text_value_has_token = no
        let ge_sanitize_text_value_scan = 0
        while ge_sanitize_text_value_scan < ge_sanitize_text_value_gn
          let ge_sanitize_text_value_scan_dec = utf8_decode_at(ge_sanitize_text_value_gb, ge_sanitize_text_value_scan)
          if ge_sanitize_text_value_scan_dec.valid == no then
            set ge_sanitize_text_value_only_combining to no
            set ge_sanitize_text_value_scan to ge_sanitize_text_value_scan + 1
          else
            set ge_sanitize_text_value_has_token to yes
            if not (combining_mark_codepoint(ge_sanitize_text_value_scan_dec.cp)) then
              set ge_sanitize_text_value_only_combining to no
            end
            set ge_sanitize_text_value_scan to ge_sanitize_text_value_scan + ge_sanitize_text_value_scan_dec.step
          end
        end
        let ge_sanitize_text_value_skip_grapheme = no
        if ge_sanitize_text_value_only_combining == yes and ge_sanitize_text_value_has_token == yes and ge_sanitize_text_value_last_replacement == yes then
          set ge_sanitize_text_value_skip_grapheme to yes
        end
        if ge_sanitize_text_value_skip_grapheme == no then
          let ge_sanitize_text_value_j = 0
          let ge_sanitize_text_value_grapheme_replaced = no
          while ge_sanitize_text_value_j < ge_sanitize_text_value_gn
            let ge_sanitize_text_value_dec = utf8_decode_at(ge_sanitize_text_value_gb, ge_sanitize_text_value_j)
            let ge_sanitize_text_value_step = ge_sanitize_text_value_dec.step
            if ge_sanitize_text_value_step < 1 then
              set ge_sanitize_text_value_step to 1
            end
            if ge_sanitize_text_value_dec.valid == no or forbidden_codepoint(ge_sanitize_text_value_dec.cp) then
              let ge_sanitize_text_value_soft = no
              if ge_sanitize_text_value_dec.valid == yes and soft_invisible_codepoint(ge_sanitize_text_value_dec.cp) then
                set ge_sanitize_text_value_soft to yes
              end
              let ge_sanitize_text_value_skip_space = no
              if ge_sanitize_text_value_grapheme_replaced == yes then
                set ge_sanitize_text_value_skip_space to yes
              else
                if ge_sanitize_text_value_last_replacement == yes and ge_sanitize_text_value_last_soft == yes and ge_sanitize_text_value_soft == yes then
                  set ge_sanitize_text_value_skip_space to yes
                end
              end
              if ge_sanitize_text_value_skip_space == no then
                set ge_sanitize_text_value_out to push(ge_sanitize_text_value_out, 32)
                set ge_sanitize_text_value_grapheme_replaced to yes
                set ge_sanitize_text_value_last_replacement to yes
                if ge_sanitize_text_value_soft == yes then
                  set ge_sanitize_text_value_last_soft to yes
                else
                  set ge_sanitize_text_value_last_soft to no
                end
              else
                set ge_sanitize_text_value_last_replacement to yes
                if ge_sanitize_text_value_soft == no then
                  set ge_sanitize_text_value_last_soft to no
                end
              end
            else
              let ge_sanitize_text_value_k = 0
              while ge_sanitize_text_value_k < ge_sanitize_text_value_step
                let ge_sanitize_text_value_bv = ge_sanitize_text_value_gb[ge_sanitize_text_value_j + ge_sanitize_text_value_k]
                if ge_sanitize_text_value_bv < 0 then
                  set ge_sanitize_text_value_bv to ge_sanitize_text_value_bv + 256
                end
                set ge_sanitize_text_value_out to push(ge_sanitize_text_value_out, ge_sanitize_text_value_bv)
                set ge_sanitize_text_value_k to ge_sanitize_text_value_k + 1
              end
              set ge_sanitize_text_value_last_replacement to no
              set ge_sanitize_text_value_last_soft to no
              set ge_sanitize_text_value_grapheme_replaced to no
            end
            set ge_sanitize_text_value_j to ge_sanitize_text_value_j + ge_sanitize_text_value_step
          end
        end
      end
      set ge_sanitize_text_value_i to ge_sanitize_text_value_i + 1
    end
    if length of ge_sanitize_text_value_out == 0 then
      give ""
    end
    give bytes.text(ge_sanitize_text_value_out)
  end

  to sanitize_float(ge_sanitize_float_value, ge_sanitize_float_fallback, ge_sanitize_float_least, ge_sanitize_float_most)
    let ge_sanitize_float_lo = ge_sanitize_float_least
    if not (is_finite_number(ge_sanitize_float_lo)) then
      set ge_sanitize_float_lo to 0 - max_coord()
    end
    let ge_sanitize_float_hi = ge_sanitize_float_most
    if not (is_finite_number(ge_sanitize_float_hi)) then
      set ge_sanitize_float_hi to max_coord()
    end
    if ge_sanitize_float_lo > ge_sanitize_float_hi then
      let ge_sanitize_float_swap = ge_sanitize_float_lo
      set ge_sanitize_float_lo to ge_sanitize_float_hi
      set ge_sanitize_float_hi to ge_sanitize_float_swap
    end
    let ge_sanitize_float_v = ge_sanitize_float_value
    if not (is_finite_number(ge_sanitize_float_v)) then
      set ge_sanitize_float_v to ge_sanitize_float_fallback
    end
    if not (is_finite_number(ge_sanitize_float_v)) then
      set ge_sanitize_float_v to ge_sanitize_float_lo
    end
    if ge_sanitize_float_v < ge_sanitize_float_lo then
      set ge_sanitize_float_v to ge_sanitize_float_lo
    end
    if ge_sanitize_float_v > ge_sanitize_float_hi then
      set ge_sanitize_float_v to ge_sanitize_float_hi
    end
    give ge_sanitize_float_v
  end

  to sanitize_whole(ge_sanitize_whole_value, ge_sanitize_whole_fallback, ge_sanitize_whole_least, ge_sanitize_whole_most)
    let ge_sanitize_whole_has_lo = no
    let ge_sanitize_whole_has_hi = no
    let ge_sanitize_whole_lo = 0
    let ge_sanitize_whole_hi = 0
    if is_finite_number(ge_sanitize_whole_least) then
      set ge_sanitize_whole_has_lo to yes
      set ge_sanitize_whole_lo to ceil(ge_sanitize_whole_least)
    end
    if is_finite_number(ge_sanitize_whole_most) then
      set ge_sanitize_whole_has_hi to yes
      set ge_sanitize_whole_hi to floor(ge_sanitize_whole_most)
    end
    if ge_sanitize_whole_has_lo == yes and ge_sanitize_whole_has_hi == yes and ge_sanitize_whole_lo > ge_sanitize_whole_hi then
      give 0
    end
    let ge_sanitize_whole_raw = ge_sanitize_whole_value
    if not (is_finite_number(ge_sanitize_whole_raw)) then
      set ge_sanitize_whole_raw to ge_sanitize_whole_fallback
    end
    if not (is_finite_number(ge_sanitize_whole_raw)) then
      if ge_sanitize_whole_has_lo == yes then
        set ge_sanitize_whole_raw to ge_sanitize_whole_lo
      else
        if ge_sanitize_whole_has_hi == yes then
          set ge_sanitize_whole_raw to ge_sanitize_whole_hi
        else
          set ge_sanitize_whole_raw to 0
        end
      end
    end
    let ge_sanitize_whole_out = floor(ge_sanitize_whole_raw)
    if ge_sanitize_whole_has_lo == yes and ge_sanitize_whole_out < ge_sanitize_whole_lo then
      set ge_sanitize_whole_out to ge_sanitize_whole_lo
    end
    if ge_sanitize_whole_has_hi == yes and ge_sanitize_whole_out > ge_sanitize_whole_hi then
      set ge_sanitize_whole_out to ge_sanitize_whole_hi
    end
    give ge_sanitize_whole_out
  end

  to sanitize_rect(ge_sanitize_rect_rect)
    let ge_sanitize_rect_rx = 0
    let ge_sanitize_rect_ry = 0
    let ge_sanitize_rect_rw = 0
    let ge_sanitize_rect_rh = 0
    if is_list(ge_sanitize_rect_rect) then
      let ge_sanitize_rect_rlen = length of ge_sanitize_rect_rect
      if ge_sanitize_rect_rlen >= 2 then
        set ge_sanitize_rect_rx to ge_sanitize_rect_rect[0]
        set ge_sanitize_rect_ry to ge_sanitize_rect_rect[1]
      end
      if ge_sanitize_rect_rlen >= 3 then
        set ge_sanitize_rect_rw to ge_sanitize_rect_rect[2]
      end
      if ge_sanitize_rect_rlen >= 4 then
        set ge_sanitize_rect_rh to ge_sanitize_rect_rect[3]
      end
    else
      if is_record(ge_sanitize_rect_rect) then
        set ge_sanitize_rect_rx to ge_sanitize_rect_rect.x
        set ge_sanitize_rect_ry to ge_sanitize_rect_rect.y
        set ge_sanitize_rect_rw to ge_sanitize_rect_rect.width
        set ge_sanitize_rect_rh to ge_sanitize_rect_rect.height
      end
    end
    let ge_sanitize_rect_bound = max_coord()
    let ge_sanitize_rect_extent = max_extent()
    let ge_sanitize_rect_sx = sanitize_whole(ge_sanitize_rect_rx, 0, 0 - ge_sanitize_rect_bound, ge_sanitize_rect_bound)
    let ge_sanitize_rect_sy = sanitize_whole(ge_sanitize_rect_ry, 0, 0 - ge_sanitize_rect_bound, ge_sanitize_rect_bound)
    let ge_sanitize_rect_sw = sanitize_whole(ge_sanitize_rect_rw, 0, 0, ge_sanitize_rect_extent)
    let ge_sanitize_rect_sh = sanitize_whole(ge_sanitize_rect_rh, 0, 0, ge_sanitize_rect_extent)
    give {x: ge_sanitize_rect_sx, y: ge_sanitize_rect_sy, width: ge_sanitize_rect_sw, height: ge_sanitize_rect_sh}
  end

  to make_rect(ge_make_rect_x, ge_make_rect_y, ge_make_rect_width, ge_make_rect_height)
    give sanitize_rect({x: ge_make_rect_x, y: ge_make_rect_y, width: ge_make_rect_width, height: ge_make_rect_height})
  end

  to rect_is_empty(ge_rect_is_empty_rect)
    let ge_rect_is_empty_r = sanitize_rect(ge_rect_is_empty_rect)
    if ge_rect_is_empty_r.width <= 0 or ge_rect_is_empty_r.height <= 0 then
      give yes
    end
    give no
  end

  to rect_contains(ge_rect_contains_rect, ge_rect_contains_x, ge_rect_contains_y)
    if not (is_finite_number(ge_rect_contains_x)) then
      give no
    end
    if not (is_finite_number(ge_rect_contains_y)) then
      give no
    end
    let ge_rect_contains_r = sanitize_rect(ge_rect_contains_rect)
    if ge_rect_contains_r.width <= 0 or ge_rect_contains_r.height <= 0 then
      give no
    end
    let ge_rect_contains_right = ge_rect_contains_r.x + ge_rect_contains_r.width
    let ge_rect_contains_bottom = ge_rect_contains_r.y + ge_rect_contains_r.height
    if ge_rect_contains_x < ge_rect_contains_r.x then
      give no
    end
    if ge_rect_contains_y < ge_rect_contains_r.y then
      give no
    end
    if ge_rect_contains_x >= ge_rect_contains_right then
      give no
    end
    if ge_rect_contains_y >= ge_rect_contains_bottom then
      give no
    end
    give yes
  end

  to rect_contains_point(ge_rect_contains_point_rect, ge_rect_contains_point_point)
    if is_record(ge_rect_contains_point_point) then
      give rect_contains(ge_rect_contains_point_rect, ge_rect_contains_point_point.x, ge_rect_contains_point_point.y)
    end
    if is_list(ge_rect_contains_point_point) then
      if length of ge_rect_contains_point_point >= 2 then
        give rect_contains(ge_rect_contains_point_rect, ge_rect_contains_point_point[0], ge_rect_contains_point_point[1])
      end
    end
    give no
  end

  to rect_intersects(ge_rect_intersects_a, ge_rect_intersects_b)
    let ge_rect_intersects_ra = sanitize_rect(ge_rect_intersects_a)
    let ge_rect_intersects_rb = sanitize_rect(ge_rect_intersects_b)
    if ge_rect_intersects_ra.width <= 0 or ge_rect_intersects_ra.height <= 0 then
      give no
    end
    if ge_rect_intersects_rb.width <= 0 or ge_rect_intersects_rb.height <= 0 then
      give no
    end
    let ge_rect_intersects_left = ge_rect_intersects_ra.x
    if ge_rect_intersects_rb.x > ge_rect_intersects_left then
      set ge_rect_intersects_left to ge_rect_intersects_rb.x
    end
    let ge_rect_intersects_top = ge_rect_intersects_ra.y
    if ge_rect_intersects_rb.y > ge_rect_intersects_top then
      set ge_rect_intersects_top to ge_rect_intersects_rb.y
    end
    let ge_rect_intersects_right = ge_rect_intersects_ra.x + ge_rect_intersects_ra.width
    if ge_rect_intersects_rb.x + ge_rect_intersects_rb.width < ge_rect_intersects_right then
      set ge_rect_intersects_right to ge_rect_intersects_rb.x + ge_rect_intersects_rb.width
    end
    let ge_rect_intersects_bottom = ge_rect_intersects_ra.y + ge_rect_intersects_ra.height
    if ge_rect_intersects_rb.y + ge_rect_intersects_rb.height < ge_rect_intersects_bottom then
      set ge_rect_intersects_bottom to ge_rect_intersects_rb.y + ge_rect_intersects_rb.height
    end
    if ge_rect_intersects_right <= ge_rect_intersects_left or ge_rect_intersects_bottom <= ge_rect_intersects_top then
      give no
    end
    give yes
  end

  to intersect_rects(ge_intersect_rects_a, ge_intersect_rects_b)
    let ge_intersect_rects_ra = sanitize_rect(ge_intersect_rects_a)
    let ge_intersect_rects_rb = sanitize_rect(ge_intersect_rects_b)
    let ge_intersect_rects_left = ge_intersect_rects_ra.x
    if ge_intersect_rects_rb.x > ge_intersect_rects_left then
      set ge_intersect_rects_left to ge_intersect_rects_rb.x
    end
    let ge_intersect_rects_top = ge_intersect_rects_ra.y
    if ge_intersect_rects_rb.y > ge_intersect_rects_top then
      set ge_intersect_rects_top to ge_intersect_rects_rb.y
    end
    let ge_intersect_rects_right = ge_intersect_rects_ra.x + ge_intersect_rects_ra.width
    if ge_intersect_rects_rb.x + ge_intersect_rects_rb.width < ge_intersect_rects_right then
      set ge_intersect_rects_right to ge_intersect_rects_rb.x + ge_intersect_rects_rb.width
    end
    let ge_intersect_rects_bottom = ge_intersect_rects_ra.y + ge_intersect_rects_ra.height
    if ge_intersect_rects_rb.y + ge_intersect_rects_rb.height < ge_intersect_rects_bottom then
      set ge_intersect_rects_bottom to ge_intersect_rects_rb.y + ge_intersect_rects_rb.height
    end
    let ge_intersect_rects_w = ge_intersect_rects_right - ge_intersect_rects_left
    let ge_intersect_rects_h = ge_intersect_rects_bottom - ge_intersect_rects_top
    if ge_intersect_rects_w < 0 then
      set ge_intersect_rects_w to 0
    end
    if ge_intersect_rects_h < 0 then
      set ge_intersect_rects_h to 0
    end
    give sanitize_rect({x: ge_intersect_rects_left, y: ge_intersect_rects_top, width: ge_intersect_rects_w, height: ge_intersect_rects_h})
  end

  to clip_rect(ge_clip_rect_a, ge_clip_rect_b)
    give intersect_rects(ge_clip_rect_a, ge_clip_rect_b)
  end

  to inset_rect_xy(ge_inset_rect_xy_rect, ge_inset_rect_xy_dx, ge_inset_rect_xy_dy)
    let ge_inset_rect_xy_r = sanitize_rect(ge_inset_rect_xy_rect)
    let ge_inset_rect_xy_ix = sanitize_whole(ge_inset_rect_xy_dx, 0, 0 - max_extent(), max_extent())
    let ge_inset_rect_xy_iy = sanitize_whole(ge_inset_rect_xy_dy, 0, 0 - max_extent(), max_extent())
    let ge_inset_rect_xy_nw = ge_inset_rect_xy_r.width - ge_inset_rect_xy_ix * 2
    let ge_inset_rect_xy_nh = ge_inset_rect_xy_r.height - ge_inset_rect_xy_iy * 2
    if ge_inset_rect_xy_nw < 0 then
      set ge_inset_rect_xy_nw to 0
    end
    if ge_inset_rect_xy_nh < 0 then
      set ge_inset_rect_xy_nh to 0
    end
    give sanitize_rect({x: ge_inset_rect_xy_r.x + ge_inset_rect_xy_ix, y: ge_inset_rect_xy_r.y + ge_inset_rect_xy_iy, width: ge_inset_rect_xy_nw, height: ge_inset_rect_xy_nh})
  end

  to inset_rect(ge_inset_rect_rect, ge_inset_rect_amount)
    give inset_rect_xy(ge_inset_rect_rect, ge_inset_rect_amount, ge_inset_rect_amount)
  end

  to offset_rect(ge_offset_rect_rect, ge_offset_rect_dx, ge_offset_rect_dy)
    let ge_offset_rect_r = sanitize_rect(ge_offset_rect_rect)
    let ge_offset_rect_ox = sanitize_whole(ge_offset_rect_dx, 0, 0 - max_extent(), max_extent())
    let ge_offset_rect_oy = sanitize_whole(ge_offset_rect_dy, 0, 0 - max_extent(), max_extent())
    give sanitize_rect({x: ge_offset_rect_r.x + ge_offset_rect_ox, y: ge_offset_rect_r.y + ge_offset_rect_oy, width: ge_offset_rect_r.width, height: ge_offset_rect_r.height})
  end

  to union_rect(ge_union_rect_a, ge_union_rect_b)
    let ge_union_rect_ra = sanitize_rect(ge_union_rect_a)
    let ge_union_rect_rb = sanitize_rect(ge_union_rect_b)
    if ge_union_rect_ra.width <= 0 or ge_union_rect_ra.height <= 0 then
      give ge_union_rect_rb
    end
    if ge_union_rect_rb.width <= 0 or ge_union_rect_rb.height <= 0 then
      give ge_union_rect_ra
    end
    let ge_union_rect_left = ge_union_rect_ra.x
    if ge_union_rect_rb.x < ge_union_rect_left then
      set ge_union_rect_left to ge_union_rect_rb.x
    end
    let ge_union_rect_top = ge_union_rect_ra.y
    if ge_union_rect_rb.y < ge_union_rect_top then
      set ge_union_rect_top to ge_union_rect_rb.y
    end
    let ge_union_rect_right = ge_union_rect_ra.x + ge_union_rect_ra.width
    if ge_union_rect_rb.x + ge_union_rect_rb.width > ge_union_rect_right then
      set ge_union_rect_right to ge_union_rect_rb.x + ge_union_rect_rb.width
    end
    let ge_union_rect_bottom = ge_union_rect_ra.y + ge_union_rect_ra.height
    if ge_union_rect_rb.y + ge_union_rect_rb.height > ge_union_rect_bottom then
      set ge_union_rect_bottom to ge_union_rect_rb.y + ge_union_rect_rb.height
    end
    let ge_union_rect_w = ge_union_rect_right - ge_union_rect_left
    let ge_union_rect_h = ge_union_rect_bottom - ge_union_rect_top
    if ge_union_rect_w > max_extent() or ge_union_rect_h > max_extent() then
      give {x: 0, y: 0, width: 0, height: 0}
    end
    if ge_union_rect_left < 0 - max_coord() then
      set ge_union_rect_left to 0 - max_coord()
    end
    if ge_union_rect_left > max_coord() then
      set ge_union_rect_left to max_coord()
    end
    if ge_union_rect_top < 0 - max_coord() then
      set ge_union_rect_top to 0 - max_coord()
    end
    if ge_union_rect_top > max_coord() then
      set ge_union_rect_top to max_coord()
    end
    give sanitize_rect({x: ge_union_rect_left, y: ge_union_rect_top, width: ge_union_rect_w, height: ge_union_rect_h})
  end

  // ---------------------------------------------------------------------------
  // Modifiers and event construction / normalization
  // ---------------------------------------------------------------------------

  to sanitize_modifiers(ge_sanitize_modifiers_value)
    let ge_sanitize_modifiers_m_shift = no
    let ge_sanitize_modifiers_m_ctrl = no
    let ge_sanitize_modifiers_m_alt = no
    let ge_sanitize_modifiers_m_meta = no
    if is_record(ge_sanitize_modifiers_value) then
      if ge_sanitize_modifiers_value.shift == yes then
        set ge_sanitize_modifiers_m_shift to yes
      end
      if ge_sanitize_modifiers_value.ctrl == yes or ge_sanitize_modifiers_value.control == yes then
        set ge_sanitize_modifiers_m_ctrl to yes
      end
      if ge_sanitize_modifiers_value.alt == yes or ge_sanitize_modifiers_value.option == yes then
        set ge_sanitize_modifiers_m_alt to yes
      end
      if ge_sanitize_modifiers_value.meta == yes or ge_sanitize_modifiers_value.cmd == yes or ge_sanitize_modifiers_value.command == yes then
        set ge_sanitize_modifiers_m_meta to yes
      end
    else
      if is_list(ge_sanitize_modifiers_value) then
        let ge_sanitize_modifiers_mi = 0
        let ge_sanitize_modifiers_scan_limit = length of ge_sanitize_modifiers_value
        if ge_sanitize_modifiers_scan_limit > max_modifier_tokens() then
          set ge_sanitize_modifiers_scan_limit to max_modifier_tokens()
        end
        while ge_sanitize_modifiers_mi < ge_sanitize_modifiers_scan_limit
          let ge_sanitize_modifiers_token = ge_sanitize_modifiers_value[ge_sanitize_modifiers_mi]
          if is_text(ge_sanitize_modifiers_token) then
            if ge_sanitize_modifiers_token == "shift" or ge_sanitize_modifiers_token == "Shift" then
              set ge_sanitize_modifiers_m_shift to yes
            end
            if ge_sanitize_modifiers_token == "ctrl" or ge_sanitize_modifiers_token == "control" or ge_sanitize_modifiers_token == "Ctrl" then
              set ge_sanitize_modifiers_m_ctrl to yes
            end
            if ge_sanitize_modifiers_token == "alt" or ge_sanitize_modifiers_token == "option" or ge_sanitize_modifiers_token == "Alt" then
              set ge_sanitize_modifiers_m_alt to yes
            end
            if ge_sanitize_modifiers_token == "meta" or ge_sanitize_modifiers_token == "cmd" or ge_sanitize_modifiers_token == "command" or ge_sanitize_modifiers_token == "Meta" then
              set ge_sanitize_modifiers_m_meta to yes
            end
          end
          if ge_sanitize_modifiers_m_shift == yes and ge_sanitize_modifiers_m_ctrl == yes and ge_sanitize_modifiers_m_alt == yes and ge_sanitize_modifiers_m_meta == yes then
            set ge_sanitize_modifiers_mi to ge_sanitize_modifiers_scan_limit
          else
            set ge_sanitize_modifiers_mi to ge_sanitize_modifiers_mi + 1
          end
        end
      else
        if is_text(ge_sanitize_modifiers_value) then
          if ge_sanitize_modifiers_value == "shift" or ge_sanitize_modifiers_value == "Shift" then
            set ge_sanitize_modifiers_m_shift to yes
          end
          if ge_sanitize_modifiers_value == "ctrl" or ge_sanitize_modifiers_value == "control" or ge_sanitize_modifiers_value == "Ctrl" then
            set ge_sanitize_modifiers_m_ctrl to yes
          end
          if ge_sanitize_modifiers_value == "alt" or ge_sanitize_modifiers_value == "option" or ge_sanitize_modifiers_value == "Alt" then
            set ge_sanitize_modifiers_m_alt to yes
          end
          if ge_sanitize_modifiers_value == "meta" or ge_sanitize_modifiers_value == "cmd" or ge_sanitize_modifiers_value == "command" or ge_sanitize_modifiers_value == "Meta" then
            set ge_sanitize_modifiers_m_meta to yes
          end
        end
      end
    end
    give {shift: ge_sanitize_modifiers_m_shift, ctrl: ge_sanitize_modifiers_m_ctrl, alt: ge_sanitize_modifiers_m_alt, meta: ge_sanitize_modifiers_m_meta}
  end

  to is_pointer_type(ge_is_pointer_type_kind)
    if not (is_text(ge_is_pointer_type_kind)) then
      give no
    end
    if ge_is_pointer_type_kind == "pointerdown" or ge_is_pointer_type_kind == "pointerup" or ge_is_pointer_type_kind == "pointermove" then
      give yes
    end
    if ge_is_pointer_type_kind == "pointercancel" or ge_is_pointer_type_kind == "pointerover" or ge_is_pointer_type_kind == "pointerout" then
      give yes
    end
    if ge_is_pointer_type_kind == "pointerenter" or ge_is_pointer_type_kind == "pointerleave" or ge_is_pointer_type_kind == "pointerrawupdate" then
      give yes
    end
    if ge_is_pointer_type_kind == "click" or ge_is_pointer_type_kind == "dblclick" or ge_is_pointer_type_kind == "contextmenu" or ge_is_pointer_type_kind == "wheel" then
      give yes
    end
    if ge_is_pointer_type_kind == "mousedown" or ge_is_pointer_type_kind == "mouseup" or ge_is_pointer_type_kind == "mousemove" then
      give yes
    end
    if ge_is_pointer_type_kind == "touchstart" or ge_is_pointer_type_kind == "touchend" or ge_is_pointer_type_kind == "touchmove" or ge_is_pointer_type_kind == "touchcancel" then
      give yes
    end
    give no
  end

  to is_key_type(ge_is_key_type_kind)
    if not (is_text(ge_is_key_type_kind)) then
      give no
    end
    if ge_is_key_type_kind == "keydown" or ge_is_key_type_kind == "keyup" or ge_is_key_type_kind == "keypress" then
      give yes
    end
    give no
  end

  to normalize_event(ge_normalize_event_event)
    let ge_normalize_event_src = ge_normalize_event_event
    if not (is_record(ge_normalize_event_src)) then
      set ge_normalize_event_src to {}
    end
    let ge_normalize_event_e_type = "unknown"
    if is_text(ge_normalize_event_src.type) then
      let ge_normalize_event_raw_type = sanitize_text_value(ge_normalize_event_src.type, max_token_length())
      if text.grapheme_count(ge_normalize_event_raw_type) > 0 then
        set ge_normalize_event_e_type to ge_normalize_event_raw_type
      end
    end
    if ge_normalize_event_e_type == "unknown" then
      if is_text(ge_normalize_event_src.kind) then
        let ge_normalize_event_raw_kind = sanitize_text_value(ge_normalize_event_src.kind, max_token_length())
        if text.grapheme_count(ge_normalize_event_raw_kind) > 0 then
          set ge_normalize_event_e_type to ge_normalize_event_raw_kind
        end
      end
    end
    let ge_normalize_event_raw_x = ge_normalize_event_src.x
    let ge_normalize_event_raw_y = ge_normalize_event_src.y
    let ge_normalize_event_x_is_number = is_number(ge_normalize_event_raw_x)
    let ge_normalize_event_y_is_number = is_number(ge_normalize_event_raw_y)
    if ge_normalize_event_x_is_number == yes and ge_normalize_event_y_is_number == yes then
      // Both primitive coordinates are present; never let a point record override them.
    else
      if ge_normalize_event_x_is_number == yes or ge_normalize_event_y_is_number == yes then
        // Partial coordinate pairs are malformed: reject instead of mixing sources.
        set ge_normalize_event_raw_x to nothing
        set ge_normalize_event_raw_y to nothing
      else
        if is_record(ge_normalize_event_src.point) then
          set ge_normalize_event_raw_x to ge_normalize_event_src.point.x
          set ge_normalize_event_raw_y to ge_normalize_event_src.point.y
        end
      end
    end
    let ge_normalize_event_point_ok = no
    let ge_normalize_event_e_x = 0
    let ge_normalize_event_e_y = 0
    if is_finite_number(ge_normalize_event_raw_x) and is_finite_number(ge_normalize_event_raw_y) then
      set ge_normalize_event_point_ok to yes
      set ge_normalize_event_e_x to sanitize_float(ge_normalize_event_raw_x, 0, 0 - max_coord(), max_coord())
      set ge_normalize_event_e_y to sanitize_float(ge_normalize_event_raw_y, 0, 0 - max_coord(), max_coord())
    end
    if ge_normalize_event_src.valid_point == no then
      set ge_normalize_event_point_ok to no
    end
    let ge_normalize_event_e_pid = sanitize_whole(ge_normalize_event_src.pointer_id, 0, 0 - 1, 1000000)
    let ge_normalize_event_e_button = sanitize_whole(ge_normalize_event_src.button, 0, 0 - 1, 64)
    let ge_normalize_event_e_buttons = sanitize_whole(ge_normalize_event_src.buttons, 0, 0, 1000000)
    let ge_normalize_event_e_dx = sanitize_float(ge_normalize_event_src.delta_x, 0, 0 - max_coord(), max_coord())
    let ge_normalize_event_e_dy = sanitize_float(ge_normalize_event_src.delta_y, 0, 0 - max_coord(), max_coord())
    let ge_normalize_event_e_key = ""
    if is_text(ge_normalize_event_src.key) then
      set ge_normalize_event_e_key to sanitize_text_value(ge_normalize_event_src.key, max_text_length())
    end
    let ge_normalize_event_e_code = ""
    if is_text(ge_normalize_event_src.code) then
      set ge_normalize_event_e_code to sanitize_text_value(ge_normalize_event_src.code, max_token_length())
    end
    let ge_normalize_event_e_text = ""
    if is_text(ge_normalize_event_src.text) then
      set ge_normalize_event_e_text to sanitize_text_value(ge_normalize_event_src.text, max_text_length())
    end
    let ge_normalize_event_e_repeat = no
    if ge_normalize_event_src.is_repeat == yes then
      set ge_normalize_event_e_repeat to yes
    end
    let ge_normalize_event_mod_src = ge_normalize_event_src.modifiers
    if ge_normalize_event_mod_src is nothing then
      set ge_normalize_event_mod_src to {shift: ge_normalize_event_src.shift, ctrl: ge_normalize_event_src.ctrl, alt: ge_normalize_event_src.alt, meta: ge_normalize_event_src.meta}
    end
    let ge_normalize_event_e_mods = sanitize_modifiers(ge_normalize_event_mod_src)
    let ge_normalize_event_e_target = nothing
    let ge_normalize_event_e_target_explicit = no
    if ge_normalize_event_src.target_explicit == yes then
      set ge_normalize_event_e_target_explicit to yes
    end
    if not (ge_normalize_event_src.target is nothing) then
      set ge_normalize_event_e_target_explicit to yes
      if is_text(ge_normalize_event_src.target) then
        let ge_normalize_event_raw_target = sanitize_text_value(ge_normalize_event_src.target, max_text_length())
        if text.grapheme_count(ge_normalize_event_raw_target) > 0 then
          set ge_normalize_event_e_target to ge_normalize_event_raw_target
        end
      else
        if is_number(ge_normalize_event_src.target) then
          let ge_normalize_event_num_target = sanitize_text_value(to_text(ge_normalize_event_src.target), max_text_length())
          if text.grapheme_count(ge_normalize_event_num_target) > 0 then
            set ge_normalize_event_e_target to ge_normalize_event_num_target
          end
        end
      end
    end
    let ge_normalize_event_e_time = sanitize_float(ge_normalize_event_src.timestamp, 0, 0, 1000000000000)
    let ge_normalize_event_e_bubbles = yes
    if ge_normalize_event_src.bubbles == no then
      set ge_normalize_event_e_bubbles to no
    end
    let ge_normalize_event_e_stopped = no
    if ge_normalize_event_src.stopped == yes or ge_normalize_event_src.stop == yes or ge_normalize_event_src.stop_propagation == yes then
      set ge_normalize_event_e_stopped to yes
    end
    if ge_normalize_event_src.propagation_stopped == yes then
      set ge_normalize_event_e_stopped to yes
    end
    let ge_normalize_event_e_imm = no
    if ge_normalize_event_src.stop_immediate == yes or ge_normalize_event_src.stopped_immediate == yes then
      set ge_normalize_event_e_imm to yes
      set ge_normalize_event_e_stopped to yes
    end
    let ge_normalize_event_e_pd = no
    if ge_normalize_event_src.prevent_default == yes or ge_normalize_event_src.default_prevented == yes then
      set ge_normalize_event_e_pd to yes
    end
    let ge_normalize_event_e_handled = no
    if ge_normalize_event_src.handled == yes then
      set ge_normalize_event_e_handled to yes
    end
    give {type: ge_normalize_event_e_type, kind: ge_normalize_event_e_type, x: ge_normalize_event_e_x, y: ge_normalize_event_e_y, valid_point: ge_normalize_event_point_ok, pointer_id: ge_normalize_event_e_pid, button: ge_normalize_event_e_button, buttons: ge_normalize_event_e_buttons, delta_x: ge_normalize_event_e_dx, delta_y: ge_normalize_event_e_dy, key: ge_normalize_event_e_key, code: ge_normalize_event_e_code, text: ge_normalize_event_e_text, is_repeat: ge_normalize_event_e_repeat, modifiers: ge_normalize_event_e_mods, target: ge_normalize_event_e_target, target_explicit: ge_normalize_event_e_target_explicit, timestamp: ge_normalize_event_e_time, bubbles: ge_normalize_event_e_bubbles, stopped: ge_normalize_event_e_stopped, propagation_stopped: ge_normalize_event_e_stopped, stop_immediate: ge_normalize_event_e_imm, default_prevented: ge_normalize_event_e_pd, handled: ge_normalize_event_e_handled}
  end

  to sanitize_event(ge_sanitize_event_event)
    give normalize_event(ge_sanitize_event_event)
  end

  to pointer_event_with(ge_pointer_event_with_kind, ge_pointer_event_with_x, ge_pointer_event_with_y, ge_pointer_event_with_options)
    let ge_pointer_event_with_opts = ge_pointer_event_with_options
    if not (is_record(ge_pointer_event_with_opts)) then
      set ge_pointer_event_with_opts to {}
    end
    let ge_pointer_event_with_etype = "pointerdown"
    if is_text(ge_pointer_event_with_kind) then
      let ge_pointer_event_with_clean_kind = sanitize_text_value(ge_pointer_event_with_kind, max_token_length())
      if text.grapheme_count(ge_pointer_event_with_clean_kind) > 0 then
        set ge_pointer_event_with_etype to ge_pointer_event_with_clean_kind
      end
    end
    let ge_pointer_event_with_mod_src = ge_pointer_event_with_opts.modifiers
    if ge_pointer_event_with_mod_src is nothing then
      set ge_pointer_event_with_mod_src to {shift: ge_pointer_event_with_opts.shift, ctrl: ge_pointer_event_with_opts.ctrl, alt: ge_pointer_event_with_opts.alt, meta: ge_pointer_event_with_opts.meta}
    end
    let ge_pointer_event_with_raw = {type: ge_pointer_event_with_etype, x: ge_pointer_event_with_x, y: ge_pointer_event_with_y, pointer_id: ge_pointer_event_with_opts.pointer_id, button: ge_pointer_event_with_opts.button, buttons: ge_pointer_event_with_opts.buttons, delta_x: ge_pointer_event_with_opts.delta_x, delta_y: ge_pointer_event_with_opts.delta_y, modifiers: ge_pointer_event_with_mod_src, target: ge_pointer_event_with_opts.target, timestamp: ge_pointer_event_with_opts.timestamp, bubbles: ge_pointer_event_with_opts.bubbles, stopped: ge_pointer_event_with_opts.stopped, stop_propagation: ge_pointer_event_with_opts.stop_propagation, stop_immediate: ge_pointer_event_with_opts.stop_immediate, prevent_default: ge_pointer_event_with_opts.prevent_default, handled: ge_pointer_event_with_opts.handled}
    give normalize_event(ge_pointer_event_with_raw)
  end

  to pointer_event(ge_pointer_event_kind, ge_pointer_event_x, ge_pointer_event_y)
    give pointer_event_with(ge_pointer_event_kind, ge_pointer_event_x, ge_pointer_event_y, {})
  end

  to key_event_with(ge_key_event_with_kind, ge_key_event_with_key, ge_key_event_with_options)
    let ge_key_event_with_opts = ge_key_event_with_options
    if not (is_record(ge_key_event_with_opts)) then
      set ge_key_event_with_opts to {}
    end
    let ge_key_event_with_etype = "keydown"
    if is_text(ge_key_event_with_kind) then
      let ge_key_event_with_clean_kind = sanitize_text_value(ge_key_event_with_kind, max_token_length())
      if text.grapheme_count(ge_key_event_with_clean_kind) > 0 then
        set ge_key_event_with_etype to ge_key_event_with_clean_kind
      end
    end
    let ge_key_event_with_ekey = ""
    if is_text(ge_key_event_with_key) then
      set ge_key_event_with_ekey to ge_key_event_with_key
    end
    let ge_key_event_with_mod_src = ge_key_event_with_opts.modifiers
    if ge_key_event_with_mod_src is nothing then
      set ge_key_event_with_mod_src to {shift: ge_key_event_with_opts.shift, ctrl: ge_key_event_with_opts.ctrl, alt: ge_key_event_with_opts.alt, meta: ge_key_event_with_opts.meta}
    end
    let ge_key_event_with_raw = {type: ge_key_event_with_etype, key: ge_key_event_with_ekey, code: ge_key_event_with_opts.code, text: ge_key_event_with_opts.text, is_repeat: ge_key_event_with_opts.is_repeat, modifiers: ge_key_event_with_mod_src, target: ge_key_event_with_opts.target, timestamp: ge_key_event_with_opts.timestamp, bubbles: ge_key_event_with_opts.bubbles, stopped: ge_key_event_with_opts.stopped, stop_propagation: ge_key_event_with_opts.stop_propagation, stop_immediate: ge_key_event_with_opts.stop_immediate, prevent_default: ge_key_event_with_opts.prevent_default, handled: ge_key_event_with_opts.handled}
    give normalize_event(ge_key_event_with_raw)
  end

  to key_event(ge_key_event_kind, ge_key_event_key)
    give key_event_with(ge_key_event_kind, ge_key_event_key, {})
  end

  to is_pointer_event(ge_is_pointer_event_event)
    let ge_is_pointer_event_ev = normalize_event(ge_is_pointer_event_event)
    give is_pointer_type(ge_is_pointer_event_ev.type)
  end

  to is_key_event(ge_is_key_event_event)
    let ge_is_key_event_ev = normalize_event(ge_is_key_event_event)
    give is_key_type(ge_is_key_event_ev.type)
  end

  to event_has_modifier(ge_event_has_modifier_event, ge_event_has_modifier_name)
    let ge_event_has_modifier_ev = normalize_event(ge_event_has_modifier_event)
    let ge_event_has_modifier_mods = ge_event_has_modifier_ev.modifiers
    if not (is_text(ge_event_has_modifier_name)) then
      give no
    end
    if ge_event_has_modifier_name == "shift" then
      give ge_event_has_modifier_mods.shift
    end
    if ge_event_has_modifier_name == "ctrl" or ge_event_has_modifier_name == "control" then
      give ge_event_has_modifier_mods.ctrl
    end
    if ge_event_has_modifier_name == "alt" or ge_event_has_modifier_name == "option" then
      give ge_event_has_modifier_mods.alt
    end
    if ge_event_has_modifier_name == "meta" or ge_event_has_modifier_name == "cmd" or ge_event_has_modifier_name == "command" then
      give ge_event_has_modifier_mods.meta
    end
    give no
  end

  // ---------------------------------------------------------------------------
  // Node and handler construction
  // ---------------------------------------------------------------------------

  to node_flag_malformed(ge_node_flag_malformed_value)
    if ge_node_flag_malformed_value is nothing then
      give no
    end
    if ge_node_flag_malformed_value == yes or ge_node_flag_malformed_value == no then
      give no
    end
    give yes
  end

  to node_state_malformed(ge_node_state_malformed_node)
    if not (is_record(ge_node_state_malformed_node)) then
      give yes
    end
    if node_flag_malformed(ge_node_state_malformed_node.visible) then
      give yes
    end
    if node_flag_malformed(ge_node_state_malformed_node.hidden) then
      give yes
    end
    if node_flag_malformed(ge_node_state_malformed_node.enabled) then
      give yes
    end
    if node_flag_malformed(ge_node_state_malformed_node.disabled) then
      give yes
    end
    if node_flag_malformed(ge_node_state_malformed_node.clip) then
      give yes
    end
    if not (ge_node_state_malformed_node.pointer_events is nothing) and not (is_text(ge_node_state_malformed_node.pointer_events)) then
      give yes
    end
    if not (ge_node_state_malformed_node.children is nothing) and not (is_list(ge_node_state_malformed_node.children)) then
      give yes
    end
    if not (ge_node_state_malformed_node.handlers is nothing) and not (is_list(ge_node_state_malformed_node.handlers)) then
      give yes
    end
    if not (ge_node_state_malformed_node.rect is nothing) and not (is_record(ge_node_state_malformed_node.rect)) and not (is_list(ge_node_state_malformed_node.rect)) then
      give yes
    end
    if not (ge_node_state_malformed_node.z is nothing) and not (is_finite_number(ge_node_state_malformed_node.z)) then
      give yes
    end
    if not (ge_node_state_malformed_node.id is nothing) and not (is_text(ge_node_state_malformed_node.id)) and not (is_number(ge_node_state_malformed_node.id)) then
      give yes
    end
    give no
  end

  to copy_value_list(ge_copy_value_list_items)
    let ge_copy_value_list_out = []
    if not (is_list(ge_copy_value_list_items)) then
      give ge_copy_value_list_out
    end
    let ge_copy_value_list_count = length of ge_copy_value_list_items
    if ge_copy_value_list_count > max_children_per_node() then
      set ge_copy_value_list_count to max_children_per_node()
    end
    if ge_copy_value_list_count <= 0 then
      give ge_copy_value_list_out
    end
    give take(ge_copy_value_list_items, ge_copy_value_list_count)
  end

  to copy_handler_record(ge_copy_handler_record_h)
    if not (is_record(ge_copy_handler_record_h)) then
      give ge_copy_handler_record_h
    end
    give {id: ge_copy_handler_record_h.id, type: ge_copy_handler_record_h.type, phase: ge_copy_handler_record_h.phase, fn: ge_copy_handler_record_h.fn}
  end

  to copy_handler_list(ge_copy_handler_list_items)
    let ge_copy_handler_list_out = []
    if not (is_list(ge_copy_handler_list_items)) then
      give ge_copy_handler_list_out
    end
    let ge_copy_handler_list_count = length of ge_copy_handler_list_items
    if ge_copy_handler_list_count > max_handlers_per_node() then
      set ge_copy_handler_list_count to max_handlers_per_node()
    end
    if ge_copy_handler_list_count <= 0 then
      give ge_copy_handler_list_out
    end
    give take(ge_copy_handler_list_items, ge_copy_handler_list_count)
  end

  to copy_node_boundary(ge_copy_node_boundary_node)
    if not (is_record(ge_copy_node_boundary_node)) then
      give ge_copy_node_boundary_node
    end
    give {id: ge_copy_node_boundary_node.id, rect: ge_copy_node_boundary_node.rect, children: ge_copy_node_boundary_node.children, handlers: ge_copy_node_boundary_node.handlers, z: ge_copy_node_boundary_node.z, enabled: ge_copy_node_boundary_node.enabled, visible: ge_copy_node_boundary_node.visible, pointer_events: ge_copy_node_boundary_node.pointer_events, clip: ge_copy_node_boundary_node.clip}
  end

  to copy_path_boundary(ge_copy_path_boundary_path)
    let ge_copy_path_boundary_out = []
    if not (is_list(ge_copy_path_boundary_path)) then
      give ge_copy_path_boundary_out
    end
    let ge_copy_path_boundary_count = length of ge_copy_path_boundary_path
    if ge_copy_path_boundary_count > max_tree_depth() + 1 then
      set ge_copy_path_boundary_count to max_tree_depth() + 1
    end
    let ge_copy_path_boundary_i = 0
    while ge_copy_path_boundary_i < ge_copy_path_boundary_count
      set ge_copy_path_boundary_out to push(ge_copy_path_boundary_out, copy_node_boundary(ge_copy_path_boundary_path[ge_copy_path_boundary_i]))
      set ge_copy_path_boundary_i to ge_copy_path_boundary_i + 1
    end
    give ge_copy_path_boundary_out
  end

  to node_id(ge_node_id_node)
    if not (is_record(ge_node_id_node)) then
      give ""
    end
    if is_text(ge_node_id_node.id) then
      let ge_node_id_clean = sanitize_text_value(ge_node_id_node.id, max_text_length())
      if text.grapheme_count(ge_node_id_clean) > 0 then
        give ge_node_id_clean
      end
    end
    if is_number(ge_node_id_node.id) then
      give sanitize_text_value(to_text(ge_node_id_node.id), max_text_length())
    end
    give ""
  end

  to node_rect(ge_node_rect_node)
    if not (is_record(ge_node_rect_node)) then
      give {x: 0, y: 0, width: 0, height: 0}
    end
    give sanitize_rect(ge_node_rect_node.rect)
  end

  to node_children(ge_node_children_node)
    if not (is_record(ge_node_children_node)) then
      give []
    end
    if is_list(ge_node_children_node.children) then
      give copy_value_list(ge_node_children_node.children)
    end
    give []
  end

  to node_handlers(ge_node_handlers_node)
    if not (is_record(ge_node_handlers_node)) then
      give []
    end
    if is_list(ge_node_handlers_node.handlers) then
      give copy_handler_list(ge_node_handlers_node.handlers)
    end
    give []
  end

  to make_node(ge_make_node_id, ge_make_node_rect, ge_make_node_options)
    let ge_make_node_opts = ge_make_node_options
    if not (is_record(ge_make_node_opts)) then
      set ge_make_node_opts to {}
    end
    let ge_make_node_nid = "node"
    if is_text(ge_make_node_id) then
      let ge_make_node_clean_id = sanitize_text_value(ge_make_node_id, max_text_length())
      if text.grapheme_count(ge_make_node_clean_id) > 0 then
        set ge_make_node_nid to ge_make_node_clean_id
      end
    else
      if is_number(ge_make_node_id) then
        let ge_make_node_num_id = sanitize_text_value(to_text(ge_make_node_id), max_text_length())
        if text.grapheme_count(ge_make_node_num_id) > 0 then
          set ge_make_node_nid to ge_make_node_num_id
        end
      end
    end
    let ge_make_node_nchildren = []
    if is_list(ge_make_node_opts.children) then
      let ge_make_node_raw_kids = ge_make_node_opts.children
      let ge_make_node_kid_count = length of ge_make_node_raw_kids
      if ge_make_node_kid_count > max_children_per_node() then
        set ge_make_node_kid_count to max_children_per_node()
      end
      if ge_make_node_kid_count > 0 then
        set ge_make_node_nchildren to take(ge_make_node_raw_kids, ge_make_node_kid_count)
      end
    end
    let ge_make_node_nhandlers = copy_handler_list(ge_make_node_opts.handlers)
    let ge_make_node_nz = sanitize_float(ge_make_node_opts.z, 0, 0 - max_extent(), max_extent())
    let ge_make_node_nenabled = yes
    if ge_make_node_opts.enabled == no or ge_make_node_opts.disabled == yes then
      set ge_make_node_nenabled to no
    end
    let ge_make_node_nvisible = yes
    if ge_make_node_opts.visible == no or ge_make_node_opts.hidden == yes then
      set ge_make_node_nvisible to no
    end
    let ge_make_node_npe = "auto"
    if is_text(ge_make_node_opts.pointer_events) then
      let ge_make_node_clean_pe = sanitize_text_value(ge_make_node_opts.pointer_events, max_token_length())
      if text.grapheme_count(ge_make_node_clean_pe) > 0 then
        set ge_make_node_npe to ge_make_node_clean_pe
      end
    end
    let ge_make_node_nclip = no
    if ge_make_node_opts.clip == yes then
      set ge_make_node_nclip to yes
    end
    give {id: ge_make_node_nid, rect: sanitize_rect(ge_make_node_rect), children: ge_make_node_nchildren, handlers: ge_make_node_nhandlers, z: ge_make_node_nz, enabled: ge_make_node_nenabled, visible: ge_make_node_nvisible, pointer_events: ge_make_node_npe, clip: ge_make_node_nclip}
  end

  to sanitize_node(ge_sanitize_node_node)
    if not (is_record(ge_sanitize_node_node)) then
      give make_node("node", {}, {})
    end
    give make_node(ge_sanitize_node_node.id, ge_sanitize_node_node.rect, {children: ge_sanitize_node_node.children, handlers: ge_sanitize_node_node.handlers, z: ge_sanitize_node_node.z, enabled: ge_sanitize_node_node.enabled, disabled: ge_sanitize_node_node.disabled, visible: ge_sanitize_node_node.visible, hidden: ge_sanitize_node_node.hidden, pointer_events: ge_sanitize_node_node.pointer_events, clip: ge_sanitize_node_node.clip})
  end

  to handler_with(ge_handler_with_hid, ge_handler_with_kind, ge_handler_with_phase, ge_handler_with_fn)
    let ge_handler_with_h_id = ""
    if is_text(ge_handler_with_hid) then
      set ge_handler_with_h_id to sanitize_text_value(ge_handler_with_hid, max_text_length())
    end
    let ge_handler_with_h_type = "*"
    if is_text(ge_handler_with_kind) then
      let ge_handler_with_clean_kind = sanitize_text_value(ge_handler_with_kind, max_token_length())
      if text.grapheme_count(ge_handler_with_clean_kind) > 0 then
        set ge_handler_with_h_type to ge_handler_with_clean_kind
      end
    end
    let ge_handler_with_h_phase = "bubble"
    if is_text(ge_handler_with_phase) then
      if ge_handler_with_phase == "capture" or ge_handler_with_phase == "bubble" or ge_handler_with_phase == "target" then
        set ge_handler_with_h_phase to ge_handler_with_phase
      end
    end
    give {id: ge_handler_with_h_id, type: ge_handler_with_h_type, phase: ge_handler_with_h_phase, fn: ge_handler_with_fn}
  end

  to handler(ge_handler_kind, ge_handler_phase, ge_handler_fn)
    give handler_with("", ge_handler_kind, ge_handler_phase, ge_handler_fn)
  end

  to add_child(ge_add_child_node, ge_add_child_child)
    let ge_add_child_base = sanitize_node(ge_add_child_node)
    let ge_add_child_kids = node_children(ge_add_child_base)
    set ge_add_child_kids to push(ge_add_child_kids, ge_add_child_child)
    give make_node(ge_add_child_base.id, ge_add_child_base.rect, {children: ge_add_child_kids, handlers: ge_add_child_base.handlers, z: ge_add_child_base.z, enabled: ge_add_child_base.enabled, visible: ge_add_child_base.visible, pointer_events: ge_add_child_base.pointer_events, clip: ge_add_child_base.clip})
  end

  to add_handler(ge_add_handler_node, ge_add_handler_h)
    let ge_add_handler_base = sanitize_node(ge_add_handler_node)
    let ge_add_handler_hs = node_handlers(ge_add_handler_base)
    if length of ge_add_handler_hs < max_handlers_per_node() then
      set ge_add_handler_hs to push(ge_add_handler_hs, ge_add_handler_h)
    end
    give make_node(ge_add_handler_base.id, ge_add_handler_base.rect, {children: ge_add_handler_base.children, handlers: ge_add_handler_hs, z: ge_add_handler_base.z, enabled: ge_add_handler_base.enabled, visible: ge_add_handler_base.visible, pointer_events: ge_add_handler_base.pointer_events, clip: ge_add_handler_base.clip})
  end

  // ---------------------------------------------------------------------------
  // Hit testing with z-order, clipping, and bounded traversal
  // ---------------------------------------------------------------------------

  to hit_beats(ge_hit_beats_a, ge_hit_beats_b)
    if ge_hit_beats_a.z > ge_hit_beats_b.z then
      give yes
    end
    if ge_hit_beats_a.z < ge_hit_beats_b.z then
      give no
    end
    if ge_hit_beats_a.order > ge_hit_beats_b.order then
      give yes
    end
    give no
  end

  to insert_hit(ge_insert_hit_hits, ge_insert_hit_cand)
    let ge_insert_hit_out = []
    let ge_insert_hit_placed = no
    let ge_insert_hit_i = 0
    let ge_insert_hit_count = length of ge_insert_hit_hits
    while ge_insert_hit_i < ge_insert_hit_count
      let ge_insert_hit_cur = ge_insert_hit_hits[ge_insert_hit_i]
      if ge_insert_hit_placed == no and hit_beats(ge_insert_hit_cand, ge_insert_hit_cur) then
        set ge_insert_hit_out to push(ge_insert_hit_out, ge_insert_hit_cand)
        set ge_insert_hit_placed to yes
      end
      set ge_insert_hit_out to push(ge_insert_hit_out, ge_insert_hit_cur)
      set ge_insert_hit_i to ge_insert_hit_i + 1
    end
    if ge_insert_hit_placed == no then
      set ge_insert_hit_out to push(ge_insert_hit_out, ge_insert_hit_cand)
    end
    give ge_insert_hit_out
  end


  to sort_hits(ge_sort_hits_hits)
    let ge_sort_hits_count = length of ge_sort_hits_hits
    if ge_sort_hits_count <= 1 then
      give ge_sort_hits_hits
    end
    if ge_sort_hits_count == 2 then
      if hit_beats(ge_sort_hits_hits[0], ge_sort_hits_hits[1]) then
        give ge_sort_hits_hits
      end
      give [ge_sort_hits_hits[1], ge_sort_hits_hits[0]]
    end
    let ge_sort_hits_current = ge_sort_hits_hits
    let ge_sort_hits_width = 1
    while ge_sort_hits_width < ge_sort_hits_count
      let ge_sort_hits_next = []
      let ge_sort_hits_start = 0
      while ge_sort_hits_start < ge_sort_hits_count
        let ge_sort_hits_mid = ge_sort_hits_start + ge_sort_hits_width
        if ge_sort_hits_mid > ge_sort_hits_count then
          set ge_sort_hits_mid to ge_sort_hits_count
        end
        let ge_sort_hits_stop = ge_sort_hits_start + ge_sort_hits_width * 2
        if ge_sort_hits_stop > ge_sort_hits_count then
          set ge_sort_hits_stop to ge_sort_hits_count
        end
        let ge_sort_hits_i = ge_sort_hits_start
        let ge_sort_hits_j = ge_sort_hits_mid
        while ge_sort_hits_i < ge_sort_hits_mid and ge_sort_hits_j < ge_sort_hits_stop
          let ge_sort_hits_a = ge_sort_hits_current[ge_sort_hits_i]
          let ge_sort_hits_b = ge_sort_hits_current[ge_sort_hits_j]
          let ge_sort_hits_take_a = no
          if ge_sort_hits_a.z > ge_sort_hits_b.z then
            set ge_sort_hits_take_a to yes
          else
            if ge_sort_hits_a.z == ge_sort_hits_b.z and ge_sort_hits_a.order > ge_sort_hits_b.order then
              set ge_sort_hits_take_a to yes
            end
          end
          if ge_sort_hits_take_a == yes then
            set ge_sort_hits_next to push(ge_sort_hits_next, ge_sort_hits_a)
            set ge_sort_hits_i to ge_sort_hits_i + 1
          else
            set ge_sort_hits_next to push(ge_sort_hits_next, ge_sort_hits_b)
            set ge_sort_hits_j to ge_sort_hits_j + 1
          end
        end
        while ge_sort_hits_i < ge_sort_hits_mid
          set ge_sort_hits_next to push(ge_sort_hits_next, ge_sort_hits_current[ge_sort_hits_i])
          set ge_sort_hits_i to ge_sort_hits_i + 1
        end
        while ge_sort_hits_j < ge_sort_hits_stop
          set ge_sort_hits_next to push(ge_sort_hits_next, ge_sort_hits_current[ge_sort_hits_j])
          set ge_sort_hits_j to ge_sort_hits_j + 1
        end
        set ge_sort_hits_start to ge_sort_hits_stop
      end
      set ge_sort_hits_current to ge_sort_hits_next
      set ge_sort_hits_width to ge_sort_hits_width * 2
    end
    give ge_sort_hits_current
  end

  to empty_hit_info(ge_empty_hit_info_x, ge_empty_hit_info_y)
    if not (is_finite_number(ge_empty_hit_info_x)) then
      set ge_empty_hit_info_x to 0
    end
    if not (is_finite_number(ge_empty_hit_info_y)) then
      set ge_empty_hit_info_y to 0
    end
    give {found: no, id: "", node: nothing, path: [], ids: [], hits: [], x: ge_empty_hit_info_x, y: ge_empty_hit_info_y, local_x: nothing, local_y: nothing, z: 0}
  end

  to path_ids(ge_path_ids_path)
    let ge_path_ids_out = []
    if not (is_list(ge_path_ids_path)) then
      give ge_path_ids_out
    end
    let ge_path_ids_limit = length of ge_path_ids_path
    if ge_path_ids_limit > max_tree_depth() + 1 then
      set ge_path_ids_limit to max_tree_depth() + 1
    end
    let ge_path_ids_i = 0
    while ge_path_ids_i < ge_path_ids_limit
      set ge_path_ids_out to push(ge_path_ids_out, node_id(ge_path_ids_path[ge_path_ids_i]))
      set ge_path_ids_i to ge_path_ids_i + 1
    end
    give ge_path_ids_out
  end

  to hit_test_all(ge_hit_test_all_root, ge_hit_test_all_x, ge_hit_test_all_y)
    let ge_hit_test_all_out = []
    if not (is_finite_number(ge_hit_test_all_x)) then
      give ge_hit_test_all_out
    end
    if not (is_finite_number(ge_hit_test_all_y)) then
      give ge_hit_test_all_out
    end
    if not (is_record(ge_hit_test_all_root)) then
      give ge_hit_test_all_out
    end
    let ge_hit_test_all_frame0 = {node: ge_hit_test_all_root, path: [], parent_z: 0, depth: 0, has_clip: no, clip: {x: 0, y: 0, width: 0, height: 0}}
    let ge_hit_test_all_stack = {frame: ge_hit_test_all_frame0, tail: nothing}
    let ge_hit_test_all_stack_count = 1
    let ge_hit_test_all_out_count = 0
    let ge_hit_test_all_visit = 0
    let ge_hit_test_all_work = 0
    while ge_hit_test_all_stack != nothing
      if ge_hit_test_all_visit >= max_hit_visits() or ge_hit_test_all_work >= max_hit_work() or guard_work_exhausted() == yes then
        set ge_hit_test_all_stack to nothing
      else
        let ge_hit_test_all_frame = ge_hit_test_all_stack.frame
        set ge_hit_test_all_stack to ge_hit_test_all_stack.tail
        set ge_hit_test_all_stack_count to ge_hit_test_all_stack_count - 1
        let ge_hit_test_all_node = ge_hit_test_all_frame.node
        let ge_hit_test_all_skip_node = no
        if not (is_record(ge_hit_test_all_node)) then
          set ge_hit_test_all_skip_node to yes
        end
        if ge_hit_test_all_skip_node == no and node_state_malformed(ge_hit_test_all_node) then
          set ge_hit_test_all_skip_node to yes
        end
        if ge_hit_test_all_frame.depth > max_tree_depth() then
          set ge_hit_test_all_skip_node to yes
        end
        if ge_hit_test_all_skip_node == no then
          if ge_hit_test_all_node.visible == no or ge_hit_test_all_node.hidden == yes then
            set ge_hit_test_all_skip_node to yes
          end
        end
        if ge_hit_test_all_skip_node == no then
          if ge_hit_test_all_node.enabled == no or ge_hit_test_all_node.disabled == yes then
            set ge_hit_test_all_skip_node to yes
          end
        end
        if ge_hit_test_all_skip_node == no and ge_hit_test_all_frame.has_clip == yes then
          if not (rect_contains(ge_hit_test_all_frame.clip, ge_hit_test_all_x, ge_hit_test_all_y)) then
            set ge_hit_test_all_skip_node to yes
          end
        end
        if ge_hit_test_all_skip_node == no then
          let ge_hit_test_all_npath = push(ge_hit_test_all_frame.path, ge_hit_test_all_node)
          let ge_hit_test_all_rect = sanitize_rect(ge_hit_test_all_node.rect)
          let ge_hit_test_all_nz = sanitize_float(ge_hit_test_all_node.z, 0, 0 - max_extent(), max_extent())
          let ge_hit_test_all_eff_z = ge_hit_test_all_frame.parent_z + ge_hit_test_all_nz
          set ge_hit_test_all_visit to ge_hit_test_all_visit + 1
          set ge_hit_test_all_work to ge_hit_test_all_work + 1
          guard_charge(1)
          let ge_hit_test_all_npe = "auto"
          let ge_hit_test_all_pe_raw = ge_hit_test_all_node.pointer_events
          if ge_hit_test_all_pe_raw == "auto" or ge_hit_test_all_pe_raw == "none" then
            guard_charge(1)
            set ge_hit_test_all_work to ge_hit_test_all_work + 1
            set ge_hit_test_all_npe to ge_hit_test_all_pe_raw
          else
            if is_text(ge_hit_test_all_pe_raw) then
              let ge_hit_test_all_pe_cost = guard_charge_text(ge_hit_test_all_pe_raw)
              if ge_hit_test_all_pe_cost < 1 then
                guard_charge(1)
                set ge_hit_test_all_pe_cost to 1
              end
              set ge_hit_test_all_work to ge_hit_test_all_work + ge_hit_test_all_pe_cost
              let ge_hit_test_all_clean_pe = sanitize_text_value(ge_hit_test_all_pe_raw, max_token_length())
              if text.grapheme_count(ge_hit_test_all_clean_pe) > 0 then
                set ge_hit_test_all_npe to ge_hit_test_all_clean_pe
              end
            end
          end
          if ge_hit_test_all_npe != "none" and rect_contains(ge_hit_test_all_rect, ge_hit_test_all_x, ge_hit_test_all_y) then
            let ge_hit_test_all_id_cost = guard_charge_text(ge_hit_test_all_node.id)
            if is_number(ge_hit_test_all_node.id) then
              let ge_hit_test_all_id_text_cost = guard_charge_text(to_text(ge_hit_test_all_node.id))
              if ge_hit_test_all_id_text_cost > ge_hit_test_all_id_cost then
                set ge_hit_test_all_id_cost to ge_hit_test_all_id_text_cost
              end
            end
            set ge_hit_test_all_work to ge_hit_test_all_work + ge_hit_test_all_id_cost
            let ge_hit_test_all_cand = {node: ge_hit_test_all_node, id: node_id(ge_hit_test_all_node), path: ge_hit_test_all_npath, x: ge_hit_test_all_x, y: ge_hit_test_all_y, local_x: ge_hit_test_all_x - ge_hit_test_all_rect.x, local_y: ge_hit_test_all_y - ge_hit_test_all_rect.y, z: ge_hit_test_all_eff_z, order: ge_hit_test_all_visit}
            let ge_hit_test_all_cap = max_hit_results()
            let ge_hit_test_all_buffer_cap = ge_hit_test_all_cap * 2
            if ge_hit_test_all_out_count >= ge_hit_test_all_buffer_cap then
              set ge_hit_test_all_work to ge_hit_test_all_work + ge_hit_test_all_out_count * 4
              guard_charge(ge_hit_test_all_out_count * 4)
              let ge_hit_test_all_sorted = sort_hits(ge_hit_test_all_out)
              set ge_hit_test_all_out to take(ge_hit_test_all_sorted, ge_hit_test_all_cap)
              set ge_hit_test_all_out_count to ge_hit_test_all_cap
              set ge_hit_test_all_work to ge_hit_test_all_work + ge_hit_test_all_out_count
              guard_charge(ge_hit_test_all_out_count)
            end
            set ge_hit_test_all_work to ge_hit_test_all_work + 1
            guard_charge(1)
            set ge_hit_test_all_out to push(ge_hit_test_all_out, ge_hit_test_all_cand)
            set ge_hit_test_all_out_count to ge_hit_test_all_out_count + 1
          end
          let ge_hit_test_all_child_has = ge_hit_test_all_frame.has_clip
          let ge_hit_test_all_child_clip = ge_hit_test_all_frame.clip
          if ge_hit_test_all_node.clip == yes then
            if ge_hit_test_all_child_has == yes then
              set ge_hit_test_all_child_clip to intersect_rects(ge_hit_test_all_child_clip, ge_hit_test_all_rect)
            else
              set ge_hit_test_all_child_clip to ge_hit_test_all_rect
            end
            set ge_hit_test_all_child_has to yes
          end
          let ge_hit_test_all_kids = ge_hit_test_all_node.children
          if is_list(ge_hit_test_all_kids) then
            let ge_hit_test_all_kcount = length of ge_hit_test_all_kids
            if ge_hit_test_all_kcount > max_children_per_node() then
              set ge_hit_test_all_kcount to max_children_per_node()
            end
            if ge_hit_test_all_kcount > 0 then
              let ge_hit_test_all_room = max_hit_visits() - ge_hit_test_all_visit - ge_hit_test_all_stack_count
              if ge_hit_test_all_room > ge_hit_test_all_kcount then
                set ge_hit_test_all_room to ge_hit_test_all_kcount
              end
              if ge_hit_test_all_room > 0 then
                let ge_hit_test_all_ki = ge_hit_test_all_room - 1
                while ge_hit_test_all_ki >= 0
                  let ge_hit_test_all_child_frame = {node: ge_hit_test_all_kids[ge_hit_test_all_ki], path: ge_hit_test_all_npath, parent_z: ge_hit_test_all_eff_z, depth: ge_hit_test_all_frame.depth + 1, has_clip: ge_hit_test_all_child_has, clip: ge_hit_test_all_child_clip}
                  set ge_hit_test_all_stack to {frame: ge_hit_test_all_child_frame, tail: ge_hit_test_all_stack}
                  set ge_hit_test_all_stack_count to ge_hit_test_all_stack_count + 1
                  set ge_hit_test_all_ki to ge_hit_test_all_ki - 1
                end
              end
            end
          end
        end
      end
    end
    if ge_hit_test_all_out_count > max_hit_results() then
      let ge_hit_test_all_final_sorted = sort_hits(ge_hit_test_all_out)
      set ge_hit_test_all_out to take(ge_hit_test_all_final_sorted, max_hit_results())
    else
      if ge_hit_test_all_out_count > 1 then
        set ge_hit_test_all_out to sort_hits(ge_hit_test_all_out)
      end
    end
    give ge_hit_test_all_out
  end

  to hit_test(ge_hit_test_root, ge_hit_test_x, ge_hit_test_y)
    let ge_hit_test_base = empty_hit_info(ge_hit_test_x, ge_hit_test_y)
    if not (is_finite_number(ge_hit_test_x)) or not (is_finite_number(ge_hit_test_y)) then
      give ge_hit_test_base
    end
    let ge_hit_test_hits = hit_test_all(ge_hit_test_root, ge_hit_test_x, ge_hit_test_y)
    if length of ge_hit_test_hits == 0 then
      give ge_hit_test_base
    end
    let ge_hit_test_top = ge_hit_test_hits[0]
    give {found: yes, id: ge_hit_test_top.id, node: ge_hit_test_top.node, path: ge_hit_test_top.path, ids: path_ids(ge_hit_test_top.path), hits: ge_hit_test_hits, x: ge_hit_test_top.x, y: ge_hit_test_top.y, local_x: ge_hit_test_top.local_x, local_y: ge_hit_test_top.local_y, z: ge_hit_test_top.z}
  end

  to hit_test_point(ge_hit_test_point_root, ge_hit_test_point_point)
    if is_record(ge_hit_test_point_point) then
      give hit_test(ge_hit_test_point_root, ge_hit_test_point_point.x, ge_hit_test_point_point.y)
    end
    if is_list(ge_hit_test_point_point) then
      if length of ge_hit_test_point_point >= 2 then
        give hit_test(ge_hit_test_point_root, ge_hit_test_point_point[0], ge_hit_test_point_point[1])
      end
    end
    give empty_hit_info(0, 0)
  end


  to tree_find_path(ge_tree_find_path_root, ge_tree_find_path_target)
    let ge_tree_find_path_result = []
    if not (is_record(ge_tree_find_path_root)) then
      give ge_tree_find_path_result
    end
    let ge_tree_find_path_target_text = ""
    if is_text(ge_tree_find_path_target) then
      set ge_tree_find_path_target_text to ge_tree_find_path_target
    else
      if is_number(ge_tree_find_path_target) then
        set ge_tree_find_path_target_text to to_text(ge_tree_find_path_target)
      end
    end
    set ge_tree_find_path_target_text to sanitize_text_value(ge_tree_find_path_target_text, max_text_length())
    if text.grapheme_count(ge_tree_find_path_target_text) == 0 then
      give ge_tree_find_path_result
    end
    let ge_tree_find_path_frame0 = {node: ge_tree_find_path_root, path: [], depth: 0}
    let ge_tree_find_path_stack = {frame: ge_tree_find_path_frame0, tail: nothing}
    let ge_tree_find_path_stack_count = 1
    let ge_tree_find_path_visit = 0
    let ge_tree_find_path_work = 0
    let ge_tree_find_path_found = no
    let ge_tree_find_path_ambiguous = no
    while ge_tree_find_path_stack != nothing and ge_tree_find_path_ambiguous == no
      if ge_tree_find_path_visit >= max_hit_visits() or ge_tree_find_path_work >= max_hit_work() or guard_work_exhausted() == yes then
        set ge_tree_find_path_stack to nothing
      else
        let ge_tree_find_path_frame = ge_tree_find_path_stack.frame
        set ge_tree_find_path_stack to ge_tree_find_path_stack.tail
        set ge_tree_find_path_stack_count to ge_tree_find_path_stack_count - 1
        let ge_tree_find_path_node = ge_tree_find_path_frame.node
        if is_record(ge_tree_find_path_node) then
          if ge_tree_find_path_frame.depth <= max_tree_depth() then
            set ge_tree_find_path_visit to ge_tree_find_path_visit + 1
            guard_charge(1)
            set ge_tree_find_path_work to ge_tree_find_path_work + 1
            if is_text(ge_tree_find_path_node.id) then
              let ge_tree_find_path_id_cost = guard_charge_text(ge_tree_find_path_node.id)
              set ge_tree_find_path_work to ge_tree_find_path_work + ge_tree_find_path_id_cost
            end
            if is_number(ge_tree_find_path_node.id) then
              let ge_tree_find_path_id_cost_n = guard_charge_text(to_text(ge_tree_find_path_node.id))
              set ge_tree_find_path_work to ge_tree_find_path_work + ge_tree_find_path_id_cost_n
            end
            let ge_tree_find_path_npath = push(ge_tree_find_path_frame.path, ge_tree_find_path_node)
            if node_id(ge_tree_find_path_node) == ge_tree_find_path_target_text then
              if ge_tree_find_path_found == yes then
                set ge_tree_find_path_ambiguous to yes
                set ge_tree_find_path_result to []
                set ge_tree_find_path_stack to nothing
              else
                set ge_tree_find_path_result to ge_tree_find_path_npath
                set ge_tree_find_path_found to yes
              end
            end
            if ge_tree_find_path_ambiguous == no then
              let ge_tree_find_path_kids = ge_tree_find_path_node.children
              if is_list(ge_tree_find_path_kids) then
                let ge_tree_find_path_kcount = length of ge_tree_find_path_kids
                if ge_tree_find_path_kcount > max_children_per_node() then
                  set ge_tree_find_path_kcount to max_children_per_node()
                end
                if ge_tree_find_path_kcount > 0 then
                  let ge_tree_find_path_room = max_hit_visits() - ge_tree_find_path_visit - ge_tree_find_path_stack_count
                  if ge_tree_find_path_room > ge_tree_find_path_kcount then
                    set ge_tree_find_path_room to ge_tree_find_path_kcount
                  end
                  if ge_tree_find_path_room > 0 then
                    let ge_tree_find_path_ki = ge_tree_find_path_room - 1
                    while ge_tree_find_path_ki >= 0
                      let ge_tree_find_path_child_frame = {node: ge_tree_find_path_kids[ge_tree_find_path_ki], path: ge_tree_find_path_npath, depth: ge_tree_find_path_frame.depth + 1}
                      set ge_tree_find_path_stack to {frame: ge_tree_find_path_child_frame, tail: ge_tree_find_path_stack}
                      set ge_tree_find_path_stack_count to ge_tree_find_path_stack_count + 1
                      set ge_tree_find_path_ki to ge_tree_find_path_ki - 1
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
    if ge_tree_find_path_ambiguous == yes then
      give []
    end
    give ge_tree_find_path_result
  end

  to find_path(ge_find_path_root, ge_find_path_target)
    give tree_find_path(ge_find_path_root, ge_find_path_target)
  end

  to node_by_id(ge_node_by_id_root, ge_node_by_id_target)
    let ge_node_by_id_path = tree_find_path(ge_node_by_id_root, ge_node_by_id_target)
    if length of ge_node_by_id_path == 0 then
      give nothing
    end
    give ge_node_by_id_path[(length of ge_node_by_id_path) - 1]
  end


  to tree_depth(ge_tree_depth_root)
    if not (is_record(ge_tree_depth_root)) then
      give 0
    end
    let ge_tree_depth_best = 0
    let ge_tree_depth_frame0 = {node: ge_tree_depth_root, depth: 0}
    let ge_tree_depth_stack = {frame: ge_tree_depth_frame0, tail: nothing}
    let ge_tree_depth_stack_count = 1
    let ge_tree_depth_visit = 0
    while ge_tree_depth_stack != nothing
      if ge_tree_depth_visit >= max_hit_visits() or guard_work_exhausted() == yes then
        set ge_tree_depth_stack to nothing
      else
        let ge_tree_depth_frame = ge_tree_depth_stack.frame
        set ge_tree_depth_stack to ge_tree_depth_stack.tail
        set ge_tree_depth_stack_count to ge_tree_depth_stack_count - 1
        let ge_tree_depth_node = ge_tree_depth_frame.node
        if is_record(ge_tree_depth_node) then
          set ge_tree_depth_visit to ge_tree_depth_visit + 1
          guard_charge(1)
          let ge_tree_depth_d = ge_tree_depth_frame.depth
          if ge_tree_depth_d < max_tree_depth() then
            let ge_tree_depth_nd = ge_tree_depth_d + 1
            if ge_tree_depth_nd > ge_tree_depth_best then
              set ge_tree_depth_best to ge_tree_depth_nd
            end
            let ge_tree_depth_kids = ge_tree_depth_node.children
            if is_list(ge_tree_depth_kids) then
              let ge_tree_depth_kcount = length of ge_tree_depth_kids
              if ge_tree_depth_kcount > max_children_per_node() then
                set ge_tree_depth_kcount to max_children_per_node()
              end
              if ge_tree_depth_kcount > 0 then
                let ge_tree_depth_room = max_hit_visits() - ge_tree_depth_visit - ge_tree_depth_stack_count
                if ge_tree_depth_room > ge_tree_depth_kcount then
                  set ge_tree_depth_room to ge_tree_depth_kcount
                end
                if ge_tree_depth_room > 0 then
                  let ge_tree_depth_ki = ge_tree_depth_room - 1
                  while ge_tree_depth_ki >= 0
                    let ge_tree_depth_child_frame = {node: ge_tree_depth_kids[ge_tree_depth_ki], depth: ge_tree_depth_nd}
                    set ge_tree_depth_stack to {frame: ge_tree_depth_child_frame, tail: ge_tree_depth_stack}
                    set ge_tree_depth_stack_count to ge_tree_depth_stack_count + 1
                    set ge_tree_depth_ki to ge_tree_depth_ki - 1
                  end
                end
              end
            end
          else
            set ge_tree_depth_best to max_tree_depth()
          end
        end
      end
    end
    give ge_tree_depth_best
  end

  // Event dispatch: capture, target, bubble
  // ---------------------------------------------------------------------------

  to event_with_target(ge_event_with_target_event, ge_event_with_target_target_id)
    let ge_event_with_target_ev = normalize_event(ge_event_with_target_event)
    let ge_event_with_target_new_target = nothing
    if is_text(ge_event_with_target_target_id) then
      let ge_event_with_target_clean_target = sanitize_text_value(ge_event_with_target_target_id, max_text_length())
      if text.grapheme_count(ge_event_with_target_clean_target) > 0 then
        set ge_event_with_target_new_target to ge_event_with_target_clean_target
      end
    end
    give {type: ge_event_with_target_ev.type, kind: ge_event_with_target_ev.kind, x: ge_event_with_target_ev.x, y: ge_event_with_target_ev.y, valid_point: ge_event_with_target_ev.valid_point, pointer_id: ge_event_with_target_ev.pointer_id, button: ge_event_with_target_ev.button, buttons: ge_event_with_target_ev.buttons, delta_x: ge_event_with_target_ev.delta_x, delta_y: ge_event_with_target_ev.delta_y, key: ge_event_with_target_ev.key, code: ge_event_with_target_ev.code, text: ge_event_with_target_ev.text, is_repeat: ge_event_with_target_ev.is_repeat, modifiers: ge_event_with_target_ev.modifiers, target: ge_event_with_target_new_target, target_explicit: yes, timestamp: ge_event_with_target_ev.timestamp, bubbles: ge_event_with_target_ev.bubbles, stopped: ge_event_with_target_ev.stopped, propagation_stopped: ge_event_with_target_ev.propagation_stopped, stop_immediate: ge_event_with_target_ev.stop_immediate, default_prevented: ge_event_with_target_ev.default_prevented, handled: ge_event_with_target_ev.handled}
  end

  to with_event_point(ge_with_event_point_event, ge_with_event_point_x, ge_with_event_point_y)
    let ge_with_event_point_ev = normalize_event(ge_with_event_point_event)
    let ge_with_event_point_point_ok = no
    let ge_with_event_point_nx = 0
    let ge_with_event_point_ny = 0
    if is_finite_number(ge_with_event_point_x) and is_finite_number(ge_with_event_point_y) then
      set ge_with_event_point_point_ok to yes
      set ge_with_event_point_nx to sanitize_float(ge_with_event_point_x, 0, 0 - max_coord(), max_coord())
      set ge_with_event_point_ny to sanitize_float(ge_with_event_point_y, 0, 0 - max_coord(), max_coord())
    end
    give {type: ge_with_event_point_ev.type, kind: ge_with_event_point_ev.kind, x: ge_with_event_point_nx, y: ge_with_event_point_ny, valid_point: ge_with_event_point_point_ok, pointer_id: ge_with_event_point_ev.pointer_id, button: ge_with_event_point_ev.button, buttons: ge_with_event_point_ev.buttons, delta_x: ge_with_event_point_ev.delta_x, delta_y: ge_with_event_point_ev.delta_y, key: ge_with_event_point_ev.key, code: ge_with_event_point_ev.code, text: ge_with_event_point_ev.text, is_repeat: ge_with_event_point_ev.is_repeat, modifiers: ge_with_event_point_ev.modifiers, target: ge_with_event_point_ev.target, target_explicit: ge_with_event_point_ev.target_explicit, timestamp: ge_with_event_point_ev.timestamp, bubbles: ge_with_event_point_ev.bubbles, stopped: ge_with_event_point_ev.stopped, propagation_stopped: ge_with_event_point_ev.propagation_stopped, stop_immediate: ge_with_event_point_ev.stop_immediate, default_prevented: ge_with_event_point_ev.default_prevented, handled: ge_with_event_point_ev.handled}
  end

  to handler_phase(ge_handler_phase_h)
    if is_record(ge_handler_phase_h) then
      if is_text(ge_handler_phase_h.phase) then
        if ge_handler_phase_h.phase == "capture" or ge_handler_phase_h.phase == "bubble" or ge_handler_phase_h.phase == "target" then
          give ge_handler_phase_h.phase
        end
      end
    end
    give "bubble"
  end

  to handler_type_name(ge_handler_type_name_h)
    if is_record(ge_handler_type_name_h) then
      if is_text(ge_handler_type_name_h.type) then
        let ge_handler_type_name_clean = sanitize_text_value(ge_handler_type_name_h.type, max_token_length())
        if text.grapheme_count(ge_handler_type_name_clean) > 0 then
          give ge_handler_type_name_clean
        end
      end
    end
    give "*"
  end

  to handler_matches(ge_handler_matches_h, ge_handler_matches_event_type, ge_handler_matches_dispatch_phase)
    if not (is_record(ge_handler_matches_h)) then
      give no
    end
    if type_of(ge_handler_matches_h.fn) != "function" then
      give no
    end
    let ge_handler_matches_htype = handler_type_name(ge_handler_matches_h)
    if ge_handler_matches_htype != "*" and ge_handler_matches_htype != ge_handler_matches_event_type then
      give no
    end
    let ge_handler_matches_hphase = handler_phase(ge_handler_matches_h)
    if ge_handler_matches_dispatch_phase == "capture" then
      if ge_handler_matches_hphase == "capture" then
        give yes
      end
      give no
    end
    if ge_handler_matches_dispatch_phase == "bubble" then
      if ge_handler_matches_hphase == "bubble" then
        give yes
      end
      give no
    end
    if ge_handler_matches_dispatch_phase == "target" then
      give yes
    end
    give no
  end

  to apply_handler_result(ge_apply_handler_result_current, ge_apply_handler_result_result)
    let ge_apply_handler_result_base = normalize_event(ge_apply_handler_result_current)
    let ge_apply_handler_result_e_type = ge_apply_handler_result_base.type
    let ge_apply_handler_result_e_kind = ge_apply_handler_result_base.kind
    let ge_apply_handler_result_e_x = ge_apply_handler_result_base.x
    let ge_apply_handler_result_e_y = ge_apply_handler_result_base.y
    let ge_apply_handler_result_e_valid = ge_apply_handler_result_base.valid_point
    let ge_apply_handler_result_e_pid = ge_apply_handler_result_base.pointer_id
    let ge_apply_handler_result_e_button = ge_apply_handler_result_base.button
    let ge_apply_handler_result_e_buttons = ge_apply_handler_result_base.buttons
    let ge_apply_handler_result_e_dx = ge_apply_handler_result_base.delta_x
    let ge_apply_handler_result_e_dy = ge_apply_handler_result_base.delta_y
    let ge_apply_handler_result_e_key = ge_apply_handler_result_base.key
    let ge_apply_handler_result_e_code = ge_apply_handler_result_base.code
    let ge_apply_handler_result_e_text = ge_apply_handler_result_base.text
    let ge_apply_handler_result_e_repeat = ge_apply_handler_result_base.is_repeat
    let ge_apply_handler_result_e_mods = ge_apply_handler_result_base.modifiers
    let ge_apply_handler_result_e_target = ge_apply_handler_result_base.target
    let ge_apply_handler_result_e_target_explicit = ge_apply_handler_result_base.target_explicit
    let ge_apply_handler_result_e_time = ge_apply_handler_result_base.timestamp
    let ge_apply_handler_result_e_bubbles = ge_apply_handler_result_base.bubbles
    let ge_apply_handler_result_e_stopped = ge_apply_handler_result_base.stopped
    let ge_apply_handler_result_e_imm = ge_apply_handler_result_base.stop_immediate
    let ge_apply_handler_result_e_pd = ge_apply_handler_result_base.default_prevented
    let ge_apply_handler_result_e_handled = ge_apply_handler_result_base.handled
    if not (is_record(ge_apply_handler_result_result)) then
      give ge_apply_handler_result_base
    end
    let ge_apply_handler_result_patches = []
    if is_record(ge_apply_handler_result_result.event) then
      set ge_apply_handler_result_patches to push(ge_apply_handler_result_patches, ge_apply_handler_result_result.event)
    end
    set ge_apply_handler_result_patches to push(ge_apply_handler_result_patches, ge_apply_handler_result_result)
    let ge_apply_handler_result_pi = 0
    while ge_apply_handler_result_pi < length of ge_apply_handler_result_patches
      let ge_apply_handler_result_patch = ge_apply_handler_result_patches[ge_apply_handler_result_pi]
      if is_finite_number(ge_apply_handler_result_patch.x) then
        set ge_apply_handler_result_e_x to sanitize_float(ge_apply_handler_result_patch.x, ge_apply_handler_result_e_x, 0 - max_coord(), max_coord())
      end
      if is_finite_number(ge_apply_handler_result_patch.y) then
        set ge_apply_handler_result_e_y to sanitize_float(ge_apply_handler_result_patch.y, ge_apply_handler_result_e_y, 0 - max_coord(), max_coord())
      end
      if ge_apply_handler_result_patch.valid_point == yes or ge_apply_handler_result_patch.valid_point == no then
        set ge_apply_handler_result_e_valid to ge_apply_handler_result_patch.valid_point
      end
      if is_number(ge_apply_handler_result_patch.pointer_id) then
        set ge_apply_handler_result_e_pid to sanitize_whole(ge_apply_handler_result_patch.pointer_id, ge_apply_handler_result_e_pid, 0 - 1, 1000000)
      end
      if is_number(ge_apply_handler_result_patch.button) then
        set ge_apply_handler_result_e_button to sanitize_whole(ge_apply_handler_result_patch.button, ge_apply_handler_result_e_button, 0 - 1, 64)
      end
      if is_number(ge_apply_handler_result_patch.buttons) then
        set ge_apply_handler_result_e_buttons to sanitize_whole(ge_apply_handler_result_patch.buttons, ge_apply_handler_result_e_buttons, 0, 1000000)
      end
      if is_number(ge_apply_handler_result_patch.delta_x) then
        set ge_apply_handler_result_e_dx to sanitize_float(ge_apply_handler_result_patch.delta_x, ge_apply_handler_result_e_dx, 0 - max_coord(), max_coord())
      end
      if is_number(ge_apply_handler_result_patch.delta_y) then
        set ge_apply_handler_result_e_dy to sanitize_float(ge_apply_handler_result_patch.delta_y, ge_apply_handler_result_e_dy, 0 - max_coord(), max_coord())
      end
      if is_text(ge_apply_handler_result_patch.key) then
        set ge_apply_handler_result_e_key to sanitize_text_value(ge_apply_handler_result_patch.key, max_text_length())
      end
      if is_text(ge_apply_handler_result_patch.code) then
        set ge_apply_handler_result_e_code to sanitize_text_value(ge_apply_handler_result_patch.code, max_token_length())
      end
      if is_text(ge_apply_handler_result_patch.text) then
        set ge_apply_handler_result_e_text to sanitize_text_value(ge_apply_handler_result_patch.text, max_text_length())
      end
      if ge_apply_handler_result_patch.is_repeat == yes or ge_apply_handler_result_patch.is_repeat == no then
        set ge_apply_handler_result_e_repeat to ge_apply_handler_result_patch.is_repeat
      end
      if is_record(ge_apply_handler_result_patch.modifiers) or is_list(ge_apply_handler_result_patch.modifiers) or is_text(ge_apply_handler_result_patch.modifiers) then
        set ge_apply_handler_result_e_mods to sanitize_modifiers(ge_apply_handler_result_patch.modifiers)
      end
      if is_finite_number(ge_apply_handler_result_patch.timestamp) then
        set ge_apply_handler_result_e_time to sanitize_float(ge_apply_handler_result_patch.timestamp, ge_apply_handler_result_e_time, 0, 1000000000000)
      end
      if ge_apply_handler_result_patch.bubbles == yes or ge_apply_handler_result_patch.bubbles == no then
        set ge_apply_handler_result_e_bubbles to ge_apply_handler_result_patch.bubbles
      end
      if ge_apply_handler_result_patch.stopped == yes or ge_apply_handler_result_patch.stop == yes or ge_apply_handler_result_patch.stop_propagation == yes then
        set ge_apply_handler_result_e_stopped to yes
      end
      if ge_apply_handler_result_patch.propagation_stopped == yes then
        set ge_apply_handler_result_e_stopped to yes
      end
      if ge_apply_handler_result_patch.stop_immediate == yes or ge_apply_handler_result_patch.stopped_immediate == yes then
        set ge_apply_handler_result_e_stopped to yes
        set ge_apply_handler_result_e_imm to yes
      end
      if ge_apply_handler_result_patch.prevent_default == yes or ge_apply_handler_result_patch.default_prevented == yes then
        set ge_apply_handler_result_e_pd to yes
      end
      if ge_apply_handler_result_patch.handled == yes then
        set ge_apply_handler_result_e_handled to yes
      end
      set ge_apply_handler_result_pi to ge_apply_handler_result_pi + 1
    end
    if ge_apply_handler_result_result.stopped == yes or ge_apply_handler_result_result.stop == yes or ge_apply_handler_result_result.stop_propagation == yes then
      set ge_apply_handler_result_e_stopped to yes
    end
    if ge_apply_handler_result_result.propagation_stopped == yes then
      set ge_apply_handler_result_e_stopped to yes
    end
    if ge_apply_handler_result_result.stop_immediate == yes or ge_apply_handler_result_result.stopped_immediate == yes then
      set ge_apply_handler_result_e_stopped to yes
      set ge_apply_handler_result_e_imm to yes
    end
    if ge_apply_handler_result_result.prevent_default == yes or ge_apply_handler_result_result.default_prevented == yes then
      set ge_apply_handler_result_e_pd to yes
    end
    if ge_apply_handler_result_result.handled == yes then
      set ge_apply_handler_result_e_handled to yes
    end
    let ge_apply_handler_result_final = {type: ge_apply_handler_result_e_type, kind: ge_apply_handler_result_e_kind, x: ge_apply_handler_result_e_x, y: ge_apply_handler_result_e_y, valid_point: ge_apply_handler_result_e_valid, pointer_id: ge_apply_handler_result_e_pid, button: ge_apply_handler_result_e_button, buttons: ge_apply_handler_result_e_buttons, delta_x: ge_apply_handler_result_e_dx, delta_y: ge_apply_handler_result_e_dy, key: ge_apply_handler_result_e_key, code: ge_apply_handler_result_e_code, text: ge_apply_handler_result_e_text, is_repeat: ge_apply_handler_result_e_repeat, modifiers: ge_apply_handler_result_e_mods, target: ge_apply_handler_result_e_target, target_explicit: ge_apply_handler_result_e_target_explicit, timestamp: ge_apply_handler_result_e_time, bubbles: ge_apply_handler_result_e_bubbles, stopped: ge_apply_handler_result_e_stopped, propagation_stopped: ge_apply_handler_result_e_stopped, stop_immediate: ge_apply_handler_result_e_imm, default_prevented: ge_apply_handler_result_e_pd, handled: ge_apply_handler_result_e_handled}
    give normalize_event(ge_apply_handler_result_final)
  end

  to run_node_handlers(ge_run_node_handlers_node, ge_run_node_handlers_ev, ge_run_node_handlers_phase, ge_run_node_handlers_delivered, ge_run_node_handlers_call_order, ge_run_node_handlers_path, ge_run_node_handlers_root, ge_run_node_handlers_target_id, ge_run_node_handlers_budget)
    let ge_run_node_handlers_out = ge_run_node_handlers_delivered
    let ge_run_node_handlers_cur_ev = ge_run_node_handlers_ev
    let ge_run_node_handlers_order = ge_run_node_handlers_call_order
    let ge_run_node_handlers_hs = node_handlers(ge_run_node_handlers_node)
    let ge_run_node_handlers_i = 0
    let ge_run_node_handlers_hcount = length of ge_run_node_handlers_hs
    if ge_run_node_handlers_hcount > max_handlers_per_node() then
      set ge_run_node_handlers_hcount to max_handlers_per_node()
    end
    let ge_run_node_handlers_cap = ge_run_node_handlers_budget
    if ge_run_node_handlers_cap > max_deliveries_per_dispatch() then
      set ge_run_node_handlers_cap to max_deliveries_per_dispatch()
    end
    if ge_run_node_handlers_cap < 0 then
      set ge_run_node_handlers_cap to 0
    end
    let ge_run_node_handlers_active = yes
    while ge_run_node_handlers_i < ge_run_node_handlers_hcount
      guard_charge(1)
      if guard_work_exhausted() == yes then
        set ge_run_node_handlers_active to no
      end
      if ge_run_node_handlers_active == yes and length of ge_run_node_handlers_out < ge_run_node_handlers_cap then
        let ge_run_node_handlers_h = ge_run_node_handlers_hs[ge_run_node_handlers_i]
        if handler_matches(ge_run_node_handlers_h, ge_run_node_handlers_cur_ev.type, ge_run_node_handlers_phase) then
          let ge_run_node_handlers_ctx = {node: copy_node_boundary(ge_run_node_handlers_node), node_id: node_id(ge_run_node_handlers_node), target_id: ge_run_node_handlers_target_id, phase: ge_run_node_handlers_phase, path: copy_value_list(ge_run_node_handlers_path), root: ge_run_node_handlers_root, event: ge_run_node_handlers_cur_ev, call_order: ge_run_node_handlers_order, handler: copy_handler_record(ge_run_node_handlers_h)}
          let ge_run_node_handlers_callback = ge_run_node_handlers_h.fn
          let ge_run_node_handlers_ok = yes
          let ge_run_node_handlers_result = nothing
          let ge_run_node_handlers_snap = {node: ge_run_node_handlers_node, ev: ge_run_node_handlers_ev, phase: ge_run_node_handlers_phase, delivered: ge_run_node_handlers_delivered, call_order: ge_run_node_handlers_call_order, path: copy_value_list(ge_run_node_handlers_path), root: ge_run_node_handlers_root, target_id: ge_run_node_handlers_target_id, budget: ge_run_node_handlers_budget, out: ge_run_node_handlers_out, cur_ev: ge_run_node_handlers_cur_ev, order: ge_run_node_handlers_order, i: ge_run_node_handlers_i, active: ge_run_node_handlers_active, hcount: ge_run_node_handlers_hcount, cap: ge_run_node_handlers_cap, hs: ge_run_node_handlers_hs, h: ge_run_node_handlers_h}
          set run_handlers_snapshot_stack to push(run_handlers_snapshot_stack, ge_run_node_handlers_snap)
          try
            set ge_run_node_handlers_result to ge_run_node_handlers_callback(ge_run_node_handlers_cur_ev, ge_run_node_handlers_ctx)
            set ge_run_node_handlers_ok to yes
          catch ge_run_node_handlers_err
            set ge_run_node_handlers_ok to no
          end
          let ge_run_node_handlers_snap_len = length of run_handlers_snapshot_stack
          let ge_run_node_handlers_restore = run_handlers_snapshot_stack[ge_run_node_handlers_snap_len - 1]
          set run_handlers_snapshot_stack to take(run_handlers_snapshot_stack, ge_run_node_handlers_snap_len - 1)
          set ge_run_node_handlers_node to ge_run_node_handlers_restore.node
          set ge_run_node_handlers_ev to ge_run_node_handlers_restore.ev
          set ge_run_node_handlers_phase to ge_run_node_handlers_restore.phase
          set ge_run_node_handlers_delivered to ge_run_node_handlers_restore.delivered
          set ge_run_node_handlers_call_order to ge_run_node_handlers_restore.call_order
          set ge_run_node_handlers_path to ge_run_node_handlers_restore.path
          set ge_run_node_handlers_root to ge_run_node_handlers_restore.root
          set ge_run_node_handlers_target_id to ge_run_node_handlers_restore.target_id
          set ge_run_node_handlers_budget to ge_run_node_handlers_restore.budget
          set ge_run_node_handlers_out to ge_run_node_handlers_restore.out
          set ge_run_node_handlers_cur_ev to ge_run_node_handlers_restore.cur_ev
          set ge_run_node_handlers_order to ge_run_node_handlers_restore.order
          set ge_run_node_handlers_i to ge_run_node_handlers_restore.i
          set ge_run_node_handlers_active to ge_run_node_handlers_restore.active
          set ge_run_node_handlers_hcount to ge_run_node_handlers_restore.hcount
          set ge_run_node_handlers_cap to ge_run_node_handlers_restore.cap
          set ge_run_node_handlers_hs to ge_run_node_handlers_restore.hs
          set ge_run_node_handlers_h to ge_run_node_handlers_restore.h
          if ge_run_node_handlers_ok == yes then
            set ge_run_node_handlers_cur_ev to apply_handler_result(ge_run_node_handlers_cur_ev, ge_run_node_handlers_result)
            let ge_run_node_handlers_hid = ""
            if is_text(ge_run_node_handlers_h.id) then
              set ge_run_node_handlers_hid to sanitize_text_value(ge_run_node_handlers_h.id, max_text_length())
            end
            set ge_run_node_handlers_out to push(ge_run_node_handlers_out, {node_id: node_id(ge_run_node_handlers_node), phase: ge_run_node_handlers_phase, handler_phase: handler_phase(ge_run_node_handlers_h), handler_id: ge_run_node_handlers_hid, handler_type: handler_type_name(ge_run_node_handlers_h), type: ge_run_node_handlers_cur_ev.type, order: ge_run_node_handlers_order})
            set ge_run_node_handlers_order to ge_run_node_handlers_order + 1
            guard_charge(1)
            if ge_run_node_handlers_cur_ev.stop_immediate == yes then
              set ge_run_node_handlers_active to no
            end
          end
        end
      end
      set ge_run_node_handlers_i to ge_run_node_handlers_i + 1
    end
    give {event: ge_run_node_handlers_cur_ev, delivered: ge_run_node_handlers_out, call_order: ge_run_node_handlers_order}
  end

  to node_accepts_events(ge_node_accepts_events_node)
    if node_state_malformed(ge_node_accepts_events_node) then
      give no
    end
    if ge_node_accepts_events_node.visible == no or ge_node_accepts_events_node.hidden == yes then
      give no
    end
    if ge_node_accepts_events_node.enabled == no or ge_node_accepts_events_node.disabled == yes then
      give no
    end
    if is_text(ge_node_accepts_events_node.pointer_events) then
      let ge_node_accepts_events_pe_cost = guard_charge_text(ge_node_accepts_events_node.pointer_events)
      if ge_node_accepts_events_pe_cost < 1 then
        guard_charge(1)
      end
      let ge_node_accepts_events_pe = sanitize_text_value(ge_node_accepts_events_node.pointer_events, max_token_length())
      if ge_node_accepts_events_pe == "none" then
        give no
      end
    end
    give yes
  end

  to resolve_target(ge_resolve_target_root, ge_resolve_target_ev)
    let ge_resolve_target_explicit = ge_resolve_target_ev.target
    if ge_resolve_target_ev.target_explicit == yes or is_text(ge_resolve_target_explicit) then
      if not (is_text(ge_resolve_target_explicit)) then
        give {path: [], hit: empty_hit_info(ge_resolve_target_ev.x, ge_resolve_target_ev.y), source: "none"}
      end
      let ge_resolve_target_clean = sanitize_text_value(ge_resolve_target_explicit, max_text_length())
      if text.grapheme_count(ge_resolve_target_clean) == 0 then
        give {path: [], hit: empty_hit_info(ge_resolve_target_ev.x, ge_resolve_target_ev.y), source: "none"}
      end
      let ge_resolve_target_p = tree_find_path(ge_resolve_target_root, ge_resolve_target_clean)
      if length of ge_resolve_target_p > 0 then
        let ge_resolve_target_state_ok = yes
        let ge_resolve_target_pi = 0
        while ge_resolve_target_pi < length of ge_resolve_target_p
          let ge_resolve_target_pn = ge_resolve_target_p[ge_resolve_target_pi]
          if node_state_malformed(ge_resolve_target_pn) then
            set ge_resolve_target_state_ok to no
          else
            if ge_resolve_target_pn.visible == no or ge_resolve_target_pn.hidden == yes then
              set ge_resolve_target_state_ok to no
            end
            if ge_resolve_target_pn.enabled == no or ge_resolve_target_pn.disabled == yes then
              set ge_resolve_target_state_ok to no
            end
            if is_text(ge_resolve_target_pn.pointer_events) then
              let ge_resolve_target_ancestor_pe_cost = guard_charge_text(ge_resolve_target_pn.pointer_events)
              if ge_resolve_target_ancestor_pe_cost < 1 then
                guard_charge(1)
              end
              let ge_resolve_target_pn_pe = sanitize_text_value(ge_resolve_target_pn.pointer_events, max_token_length())
              if ge_resolve_target_pn_pe == "none" then
                set ge_resolve_target_state_ok to no
              end
            end
          end
          set ge_resolve_target_pi to ge_resolve_target_pi + 1
        end
        let ge_resolve_target_tnode = ge_resolve_target_p[(length of ge_resolve_target_p) - 1]
        if ge_resolve_target_state_ok == yes then
          let ge_resolve_target_hit = {found: yes, id: node_id(ge_resolve_target_tnode), node: ge_resolve_target_tnode, path: ge_resolve_target_p, ids: path_ids(ge_resolve_target_p), hits: [], x: ge_resolve_target_ev.x, y: ge_resolve_target_ev.y, local_x: nothing, local_y: nothing, z: 0}
          give {path: ge_resolve_target_p, hit: ge_resolve_target_hit, source: "explicit"}
        end
      end
      give {path: [], hit: empty_hit_info(ge_resolve_target_ev.x, ge_resolve_target_ev.y), source: "none"}
    end
    if is_pointer_type(ge_resolve_target_ev.type) then
      if ge_resolve_target_ev.valid_point == yes then
        let ge_resolve_target_hit = hit_test(ge_resolve_target_root, ge_resolve_target_ev.x, ge_resolve_target_ev.y)
        if ge_resolve_target_hit.found then
          give {path: ge_resolve_target_hit.path, hit: ge_resolve_target_hit, source: "hit"}
        end
        give {path: [], hit: ge_resolve_target_hit, source: "none"}
      end
      give {path: [], hit: empty_hit_info(ge_resolve_target_ev.x, ge_resolve_target_ev.y), source: "none"}
    end
    if is_record(ge_resolve_target_root) and node_accepts_events(ge_resolve_target_root) then
      give {path: [ge_resolve_target_root], hit: empty_hit_info(ge_resolve_target_ev.x, ge_resolve_target_ev.y), source: "root"}
    end
    give {path: [], hit: empty_hit_info(ge_resolve_target_ev.x, ge_resolve_target_ev.y), source: "none"}
  end

  to build_dispatch_result(ge_build_dispatch_result_root, ge_build_dispatch_result_ev, ge_build_dispatch_result_resolved, ge_build_dispatch_result_budget)
    let ge_build_dispatch_result_snap_base = length of build_dispatch_snapshot_stack
    let ge_build_dispatch_result_out = nothing
    let ge_build_dispatch_result_ok = yes
    let ge_build_dispatch_result_wrap = {snap_base: ge_build_dispatch_result_snap_base}
    set build_dispatch_result_wrapper_stack to push(build_dispatch_result_wrapper_stack, ge_build_dispatch_result_wrap)
    try
      set ge_build_dispatch_result_out to build_dispatch_result_inner(ge_build_dispatch_result_root, ge_build_dispatch_result_ev, ge_build_dispatch_result_resolved, ge_build_dispatch_result_budget)
      set ge_build_dispatch_result_ok to yes
    catch ge_build_dispatch_result_err
      set ge_build_dispatch_result_ok to no
    end
    let ge_build_dispatch_result_wrap_len = length of build_dispatch_result_wrapper_stack
    let ge_build_dispatch_result_wrap_restore = build_dispatch_result_wrapper_stack[ge_build_dispatch_result_wrap_len - 1]
    set build_dispatch_result_wrapper_stack to take(build_dispatch_result_wrapper_stack, ge_build_dispatch_result_wrap_len - 1)
    set build_dispatch_snapshot_stack to take(build_dispatch_snapshot_stack, ge_build_dispatch_result_wrap_restore.snap_base)
    if ge_build_dispatch_result_ok == yes then
      give ge_build_dispatch_result_out
    end
    give 1 / 0
  end

  to build_dispatch_result_inner(ge_build_dispatch_result_root, ge_build_dispatch_result_ev, ge_build_dispatch_result_resolved, ge_build_dispatch_result_budget)
    if length of ge_build_dispatch_result_resolved.path == 0 then
      give {event: ge_build_dispatch_result_ev, target: nothing, target_id: "", path: [], path_ids: [], hit: ge_build_dispatch_result_resolved.hit, target_source: ge_build_dispatch_result_resolved.source, delivered: [], delivered_count: 0, stopped: ge_build_dispatch_result_ev.propagation_stopped, stop_immediate: ge_build_dispatch_result_ev.stop_immediate, default_prevented: ge_build_dispatch_result_ev.default_prevented, handled: ge_build_dispatch_result_ev.handled}
    end
    let ge_build_dispatch_result_path = ge_build_dispatch_result_resolved.path
    let ge_build_dispatch_result_target_node = ge_build_dispatch_result_path[(length of ge_build_dispatch_result_path) - 1]
    let ge_build_dispatch_result_target_id = node_id(ge_build_dispatch_result_target_node)
    let ge_build_dispatch_result_cur_ev = ge_build_dispatch_result_ev
    let ge_build_dispatch_result_delivered = []
    let ge_build_dispatch_result_call_order = 0
    let ge_build_dispatch_result_tindex = (length of ge_build_dispatch_result_path) - 1
    let ge_build_dispatch_result_i = 0
    while ge_build_dispatch_result_i < ge_build_dispatch_result_tindex
      if ge_build_dispatch_result_cur_ev.propagation_stopped == no and ge_build_dispatch_result_cur_ev.stop_immediate == no and length of node_handlers(ge_build_dispatch_result_path[ge_build_dispatch_result_i]) > 0 then
        let ge_build_dispatch_result_snap_c = {root: ge_build_dispatch_result_root, ev: ge_build_dispatch_result_ev, resolved: ge_build_dispatch_result_resolved, budget: ge_build_dispatch_result_budget, path: copy_value_list(ge_build_dispatch_result_path), target_node: copy_node_boundary(ge_build_dispatch_result_target_node), target_id: ge_build_dispatch_result_target_id, cur_ev: ge_build_dispatch_result_cur_ev, delivered: copy_value_list(ge_build_dispatch_result_delivered), call_order: ge_build_dispatch_result_call_order, tindex: ge_build_dispatch_result_tindex, i: ge_build_dispatch_result_i}
        set build_dispatch_snapshot_stack to push(build_dispatch_snapshot_stack, ge_build_dispatch_result_snap_c)
        let ge_build_dispatch_result_rres_c = nothing
        let ge_build_dispatch_result_run_c_ok = yes
        try
          set ge_build_dispatch_result_rres_c to run_node_handlers(ge_build_dispatch_result_path[ge_build_dispatch_result_i], ge_build_dispatch_result_cur_ev, "capture", ge_build_dispatch_result_delivered, ge_build_dispatch_result_call_order, ge_build_dispatch_result_path, ge_build_dispatch_result_root, ge_build_dispatch_result_target_id, ge_build_dispatch_result_budget)
          set ge_build_dispatch_result_run_c_ok to yes
        catch ge_build_dispatch_result_run_c_err
          set ge_build_dispatch_result_run_c_ok to no
        end
        let ge_build_dispatch_result_snap_c_len = length of build_dispatch_snapshot_stack
        let ge_build_dispatch_result_restore_c = build_dispatch_snapshot_stack[ge_build_dispatch_result_snap_c_len - 1]
        set build_dispatch_snapshot_stack to take(build_dispatch_snapshot_stack, ge_build_dispatch_result_snap_c_len - 1)
        set ge_build_dispatch_result_root to ge_build_dispatch_result_restore_c.root
        set ge_build_dispatch_result_ev to ge_build_dispatch_result_restore_c.ev
        set ge_build_dispatch_result_resolved to ge_build_dispatch_result_restore_c.resolved
        set ge_build_dispatch_result_budget to ge_build_dispatch_result_restore_c.budget
        set ge_build_dispatch_result_path to ge_build_dispatch_result_restore_c.path
        set ge_build_dispatch_result_target_node to ge_build_dispatch_result_restore_c.target_node
        set ge_build_dispatch_result_target_id to ge_build_dispatch_result_restore_c.target_id
        set ge_build_dispatch_result_cur_ev to ge_build_dispatch_result_restore_c.cur_ev
        set ge_build_dispatch_result_delivered to ge_build_dispatch_result_restore_c.delivered
        set ge_build_dispatch_result_call_order to ge_build_dispatch_result_restore_c.call_order
        set ge_build_dispatch_result_tindex to ge_build_dispatch_result_restore_c.tindex
        set ge_build_dispatch_result_i to ge_build_dispatch_result_restore_c.i
        if ge_build_dispatch_result_run_c_ok == no then
          give 1 / 0
        end
        set ge_build_dispatch_result_cur_ev to ge_build_dispatch_result_rres_c.event
        set ge_build_dispatch_result_delivered to ge_build_dispatch_result_rres_c.delivered
        set ge_build_dispatch_result_call_order to ge_build_dispatch_result_rres_c.call_order
      end
      set ge_build_dispatch_result_i to ge_build_dispatch_result_i + 1
    end
    if ge_build_dispatch_result_cur_ev.propagation_stopped == no and ge_build_dispatch_result_cur_ev.stop_immediate == no and length of node_handlers(ge_build_dispatch_result_target_node) > 0 then
      let ge_build_dispatch_result_snap_t = {root: ge_build_dispatch_result_root, ev: ge_build_dispatch_result_ev, resolved: ge_build_dispatch_result_resolved, budget: ge_build_dispatch_result_budget, path: copy_value_list(ge_build_dispatch_result_path), target_node: copy_node_boundary(ge_build_dispatch_result_target_node), target_id: ge_build_dispatch_result_target_id, cur_ev: ge_build_dispatch_result_cur_ev, delivered: copy_value_list(ge_build_dispatch_result_delivered), call_order: ge_build_dispatch_result_call_order, tindex: ge_build_dispatch_result_tindex, i: ge_build_dispatch_result_i}
      set build_dispatch_snapshot_stack to push(build_dispatch_snapshot_stack, ge_build_dispatch_result_snap_t)
      let ge_build_dispatch_result_rres_t = nothing
      let ge_build_dispatch_result_run_t_ok = yes
      try
        set ge_build_dispatch_result_rres_t to run_node_handlers(ge_build_dispatch_result_target_node, ge_build_dispatch_result_cur_ev, "target", ge_build_dispatch_result_delivered, ge_build_dispatch_result_call_order, ge_build_dispatch_result_path, ge_build_dispatch_result_root, ge_build_dispatch_result_target_id, ge_build_dispatch_result_budget)
        set ge_build_dispatch_result_run_t_ok to yes
      catch ge_build_dispatch_result_run_t_err
        set ge_build_dispatch_result_run_t_ok to no
      end
      let ge_build_dispatch_result_snap_t_len = length of build_dispatch_snapshot_stack
      let ge_build_dispatch_result_restore_t = build_dispatch_snapshot_stack[ge_build_dispatch_result_snap_t_len - 1]
      set build_dispatch_snapshot_stack to take(build_dispatch_snapshot_stack, ge_build_dispatch_result_snap_t_len - 1)
      set ge_build_dispatch_result_root to ge_build_dispatch_result_restore_t.root
      set ge_build_dispatch_result_ev to ge_build_dispatch_result_restore_t.ev
      set ge_build_dispatch_result_resolved to ge_build_dispatch_result_restore_t.resolved
      set ge_build_dispatch_result_budget to ge_build_dispatch_result_restore_t.budget
      set ge_build_dispatch_result_path to ge_build_dispatch_result_restore_t.path
      set ge_build_dispatch_result_target_node to ge_build_dispatch_result_restore_t.target_node
      set ge_build_dispatch_result_target_id to ge_build_dispatch_result_restore_t.target_id
      set ge_build_dispatch_result_cur_ev to ge_build_dispatch_result_restore_t.cur_ev
      set ge_build_dispatch_result_delivered to ge_build_dispatch_result_restore_t.delivered
      set ge_build_dispatch_result_call_order to ge_build_dispatch_result_restore_t.call_order
      set ge_build_dispatch_result_tindex to ge_build_dispatch_result_restore_t.tindex
      set ge_build_dispatch_result_i to ge_build_dispatch_result_restore_t.i
      if ge_build_dispatch_result_run_t_ok == no then
        give 1 / 0
      end
      set ge_build_dispatch_result_cur_ev to ge_build_dispatch_result_rres_t.event
      set ge_build_dispatch_result_delivered to ge_build_dispatch_result_rres_t.delivered
      set ge_build_dispatch_result_call_order to ge_build_dispatch_result_rres_t.call_order
    end
    if ge_build_dispatch_result_cur_ev.bubbles == yes then
      if ge_build_dispatch_result_cur_ev.propagation_stopped == no and ge_build_dispatch_result_cur_ev.stop_immediate == no then
        let ge_build_dispatch_result_bi = ge_build_dispatch_result_tindex - 1
        while ge_build_dispatch_result_bi >= 0
          if ge_build_dispatch_result_cur_ev.propagation_stopped == no and ge_build_dispatch_result_cur_ev.stop_immediate == no and length of node_handlers(ge_build_dispatch_result_path[ge_build_dispatch_result_bi]) > 0 then
            let ge_build_dispatch_result_snap_b = {root: ge_build_dispatch_result_root, ev: ge_build_dispatch_result_ev, resolved: ge_build_dispatch_result_resolved, budget: ge_build_dispatch_result_budget, path: copy_value_list(ge_build_dispatch_result_path), target_node: copy_node_boundary(ge_build_dispatch_result_target_node), target_id: ge_build_dispatch_result_target_id, cur_ev: ge_build_dispatch_result_cur_ev, delivered: copy_value_list(ge_build_dispatch_result_delivered), call_order: ge_build_dispatch_result_call_order, tindex: ge_build_dispatch_result_tindex, i: ge_build_dispatch_result_i, bi: ge_build_dispatch_result_bi}
            set build_dispatch_snapshot_stack to push(build_dispatch_snapshot_stack, ge_build_dispatch_result_snap_b)
            let ge_build_dispatch_result_rres_b = nothing
            let ge_build_dispatch_result_run_b_ok = yes
            try
              set ge_build_dispatch_result_rres_b to run_node_handlers(ge_build_dispatch_result_path[ge_build_dispatch_result_bi], ge_build_dispatch_result_cur_ev, "bubble", ge_build_dispatch_result_delivered, ge_build_dispatch_result_call_order, ge_build_dispatch_result_path, ge_build_dispatch_result_root, ge_build_dispatch_result_target_id, ge_build_dispatch_result_budget)
              set ge_build_dispatch_result_run_b_ok to yes
            catch ge_build_dispatch_result_run_b_err
              set ge_build_dispatch_result_run_b_ok to no
            end
            let ge_build_dispatch_result_snap_b_len = length of build_dispatch_snapshot_stack
            let ge_build_dispatch_result_restore_b = build_dispatch_snapshot_stack[ge_build_dispatch_result_snap_b_len - 1]
            set build_dispatch_snapshot_stack to take(build_dispatch_snapshot_stack, ge_build_dispatch_result_snap_b_len - 1)
            set ge_build_dispatch_result_root to ge_build_dispatch_result_restore_b.root
            set ge_build_dispatch_result_ev to ge_build_dispatch_result_restore_b.ev
            set ge_build_dispatch_result_resolved to ge_build_dispatch_result_restore_b.resolved
            set ge_build_dispatch_result_budget to ge_build_dispatch_result_restore_b.budget
            set ge_build_dispatch_result_path to ge_build_dispatch_result_restore_b.path
            set ge_build_dispatch_result_target_node to ge_build_dispatch_result_restore_b.target_node
            set ge_build_dispatch_result_target_id to ge_build_dispatch_result_restore_b.target_id
            set ge_build_dispatch_result_cur_ev to ge_build_dispatch_result_restore_b.cur_ev
            set ge_build_dispatch_result_delivered to ge_build_dispatch_result_restore_b.delivered
            set ge_build_dispatch_result_call_order to ge_build_dispatch_result_restore_b.call_order
            set ge_build_dispatch_result_tindex to ge_build_dispatch_result_restore_b.tindex
            set ge_build_dispatch_result_i to ge_build_dispatch_result_restore_b.i
            set ge_build_dispatch_result_bi to ge_build_dispatch_result_restore_b.bi
            if ge_build_dispatch_result_run_b_ok == no then
              give 1 / 0
            end
            set ge_build_dispatch_result_cur_ev to ge_build_dispatch_result_rres_b.event
            set ge_build_dispatch_result_delivered to ge_build_dispatch_result_rres_b.delivered
            set ge_build_dispatch_result_call_order to ge_build_dispatch_result_rres_b.call_order
          end
          set ge_build_dispatch_result_bi to ge_build_dispatch_result_bi - 1
        end
      end
    end
    give {event: ge_build_dispatch_result_cur_ev, target: ge_build_dispatch_result_target_node, target_id: ge_build_dispatch_result_target_id, path: ge_build_dispatch_result_path, path_ids: path_ids(ge_build_dispatch_result_path), hit: ge_build_dispatch_result_resolved.hit, target_source: ge_build_dispatch_result_resolved.source, delivered: ge_build_dispatch_result_delivered, delivered_count: length of ge_build_dispatch_result_delivered, stopped: ge_build_dispatch_result_cur_ev.propagation_stopped, stop_immediate: ge_build_dispatch_result_cur_ev.stop_immediate, default_prevented: ge_build_dispatch_result_cur_ev.default_prevented, handled: ge_build_dispatch_result_cur_ev.handled}
  end

  to dispatch_empty_result(ge_dispatch_empty_result_event)
    let ge_dispatch_empty_result_ev = normalize_event(ge_dispatch_empty_result_event)
    give {event: ge_dispatch_empty_result_ev, target: nothing, target_id: "", path: [], path_ids: [], hit: empty_hit_info(ge_dispatch_empty_result_ev.x, ge_dispatch_empty_result_ev.y), target_source: "none", delivered: [], delivered_count: 0, stopped: ge_dispatch_empty_result_ev.propagation_stopped, stop_immediate: ge_dispatch_empty_result_ev.stop_immediate, default_prevented: ge_dispatch_empty_result_ev.default_prevented, handled: ge_dispatch_empty_result_ev.handled}
  end

  to dispatch_with_budget_inner(ge_dispatch_with_budget_root, ge_dispatch_with_budget_event, ge_dispatch_with_budget_budget)
    let ge_dispatch_with_budget_ev = normalize_event(ge_dispatch_with_budget_event)
    if not (is_record(ge_dispatch_with_budget_root)) then
      give dispatch_empty_result(ge_dispatch_with_budget_ev)
    end
    let ge_dispatch_with_budget_resolved = resolve_target(ge_dispatch_with_budget_root, ge_dispatch_with_budget_ev)
    give build_dispatch_result(ge_dispatch_with_budget_root, ge_dispatch_with_budget_ev, ge_dispatch_with_budget_resolved, ge_dispatch_with_budget_budget)
  end

  to dispatch_with_budget(ge_dispatch_with_budget_root, ge_dispatch_with_budget_event, ge_dispatch_with_budget_budget)
    if runtime_guard.depth >= max_dispatch_depth() then
      set runtime_guard.last_work to 0
      give dispatch_empty_result(ge_dispatch_with_budget_event)
    end
    if runtime_guard.depth == 0 then
      set runtime_guard.work to 0
    end
    let ge_dispatch_with_budget_start_work = runtime_guard.work
    let ge_dispatch_with_budget_run_base = length of run_handlers_snapshot_stack
    let ge_dispatch_with_budget_dispatch_base = length of build_dispatch_snapshot_stack
    let ge_dispatch_with_budget_overlay_base = length of build_overlay_snapshot_stack
    let ge_dispatch_with_budget_frame = {start_work: ge_dispatch_with_budget_start_work, run_base: ge_dispatch_with_budget_run_base, dispatch_base: ge_dispatch_with_budget_dispatch_base, overlay_base: ge_dispatch_with_budget_overlay_base, event: ge_dispatch_with_budget_event}
    set dispatch_budget_frames to push(dispatch_budget_frames, ge_dispatch_with_budget_frame)
    set runtime_guard.depth to runtime_guard.depth + 1
    let ge_dispatch_with_budget_out = nothing
    let ge_dispatch_with_budget_ok = yes
    try
      set ge_dispatch_with_budget_out to dispatch_with_budget_inner(ge_dispatch_with_budget_root, ge_dispatch_with_budget_event, ge_dispatch_with_budget_budget)
      set ge_dispatch_with_budget_ok to yes
    catch ge_dispatch_with_budget_err
      set ge_dispatch_with_budget_ok to no
    end
    set runtime_guard.depth to runtime_guard.depth - 1
    let ge_dispatch_with_budget_frame_len = length of dispatch_budget_frames
    let ge_dispatch_with_budget_restore = dispatch_budget_frames[ge_dispatch_with_budget_frame_len - 1]
    set dispatch_budget_frames to take(dispatch_budget_frames, ge_dispatch_with_budget_frame_len - 1)
    set run_handlers_snapshot_stack to take(run_handlers_snapshot_stack, ge_dispatch_with_budget_restore.run_base)
    set build_dispatch_snapshot_stack to take(build_dispatch_snapshot_stack, ge_dispatch_with_budget_restore.dispatch_base)
    set build_overlay_snapshot_stack to take(build_overlay_snapshot_stack, ge_dispatch_with_budget_restore.overlay_base)
    let ge_dispatch_with_budget_spent = runtime_guard.work - ge_dispatch_with_budget_restore.start_work
    if ge_dispatch_with_budget_spent < 0 then
      set ge_dispatch_with_budget_spent to 0
    end
    set runtime_guard.last_work to ge_dispatch_with_budget_spent
    if runtime_guard.depth == 0 then
      set runtime_guard.work to 0
    end
    if ge_dispatch_with_budget_ok == yes then
      give ge_dispatch_with_budget_out
    end
    give dispatch_empty_result(ge_dispatch_with_budget_restore.event)
  end

  to count_matching_handlers(ge_count_matching_handlers_node, ge_count_matching_handlers_type, ge_count_matching_handlers_phase, ge_count_matching_handlers_work)
    let ge_count_matching_handlers_total = 0
    let ge_count_matching_handlers_scans = 0
    let ge_count_matching_handlers_exhausted = no
    let ge_count_matching_handlers_work_v = ge_count_matching_handlers_work
    if not (is_finite_number(ge_count_matching_handlers_work_v)) then
      set ge_count_matching_handlers_work_v to 0
    end
    if ge_count_matching_handlers_work_v < 0 then
      set ge_count_matching_handlers_work_v to 0
    end
    let ge_count_matching_handlers_hs = node_handlers(ge_count_matching_handlers_node)
    let ge_count_matching_handlers_limit = length of ge_count_matching_handlers_hs
    if ge_count_matching_handlers_limit > max_handlers_per_node() then
      set ge_count_matching_handlers_limit to max_handlers_per_node()
    end
    let ge_count_matching_handlers_i = 0
    while ge_count_matching_handlers_i < ge_count_matching_handlers_limit and ge_count_matching_handlers_exhausted == no
      if ge_count_matching_handlers_work_v <= 0 then
        set ge_count_matching_handlers_exhausted to yes
      else
        set ge_count_matching_handlers_work_v to ge_count_matching_handlers_work_v - 1
        set ge_count_matching_handlers_scans to ge_count_matching_handlers_scans + 1
        if handler_matches(ge_count_matching_handlers_hs[ge_count_matching_handlers_i], ge_count_matching_handlers_type, ge_count_matching_handlers_phase) then
          set ge_count_matching_handlers_total to ge_count_matching_handlers_total + 1
        end
        set ge_count_matching_handlers_i to ge_count_matching_handlers_i + 1
      end
    end
    give {count: ge_count_matching_handlers_total, scans: ge_count_matching_handlers_scans, exhausted: ge_count_matching_handlers_exhausted, remaining: ge_count_matching_handlers_work_v}
  end

  to estimate_dispatch_deliveries(ge_estimate_dispatch_deliveries_root, ge_estimate_dispatch_deliveries_event, ge_estimate_dispatch_deliveries_budget, ge_estimate_dispatch_deliveries_work)
    let ge_estimate_dispatch_deliveries_ev = normalize_event(ge_estimate_dispatch_deliveries_event)
    let ge_estimate_dispatch_deliveries_total = 0
    let ge_estimate_dispatch_deliveries_scans = 0
    let ge_estimate_dispatch_deliveries_exhausted = no
    let ge_estimate_dispatch_deliveries_scan_base = runtime_guard.scan_work
    let ge_estimate_dispatch_deliveries_traversal = 0
    if not (is_record(ge_estimate_dispatch_deliveries_root)) then
      give {estimate: 0, scans: 0, exhausted: no, traversal: 0}
    end
    let ge_estimate_dispatch_deliveries_budget_v = ge_estimate_dispatch_deliveries_budget
    if not (is_finite_number(ge_estimate_dispatch_deliveries_budget_v)) then
      set ge_estimate_dispatch_deliveries_budget_v to 0
    end
    if ge_estimate_dispatch_deliveries_budget_v > max_deliveries_per_dispatch() then
      set ge_estimate_dispatch_deliveries_budget_v to max_deliveries_per_dispatch()
    end
    if ge_estimate_dispatch_deliveries_budget_v <= 0 then
      give {estimate: 0, scans: 0, exhausted: no, traversal: 0}
    end
    let ge_estimate_dispatch_deliveries_work_v = ge_estimate_dispatch_deliveries_work
    if not (is_finite_number(ge_estimate_dispatch_deliveries_work_v)) then
      set ge_estimate_dispatch_deliveries_work_v to 0
    end
    if ge_estimate_dispatch_deliveries_work_v < 0 then
      set ge_estimate_dispatch_deliveries_work_v to 0
    end
    let ge_estimate_dispatch_deliveries_resolved = resolve_target(ge_estimate_dispatch_deliveries_root, ge_estimate_dispatch_deliveries_ev)
    set ge_estimate_dispatch_deliveries_traversal to runtime_guard.scan_work - ge_estimate_dispatch_deliveries_scan_base
    if ge_estimate_dispatch_deliveries_traversal < 0 then
      set ge_estimate_dispatch_deliveries_traversal to 0
    end
    let ge_estimate_dispatch_deliveries_path = ge_estimate_dispatch_deliveries_resolved.path
    let ge_estimate_dispatch_deliveries_len = length of ge_estimate_dispatch_deliveries_path
    if ge_estimate_dispatch_deliveries_len == 0 then
      give {estimate: 0, scans: 0, exhausted: no, traversal: ge_estimate_dispatch_deliveries_traversal}
    end
    let ge_estimate_dispatch_deliveries_tindex = ge_estimate_dispatch_deliveries_len - 1
    let ge_estimate_dispatch_deliveries_i = 0
    while ge_estimate_dispatch_deliveries_i < ge_estimate_dispatch_deliveries_tindex and ge_estimate_dispatch_deliveries_total < ge_estimate_dispatch_deliveries_budget_v and ge_estimate_dispatch_deliveries_exhausted == no
      let ge_estimate_dispatch_deliveries_cres = count_matching_handlers(ge_estimate_dispatch_deliveries_path[ge_estimate_dispatch_deliveries_i], ge_estimate_dispatch_deliveries_ev.type, "capture", ge_estimate_dispatch_deliveries_work_v)
      set ge_estimate_dispatch_deliveries_total to ge_estimate_dispatch_deliveries_total + ge_estimate_dispatch_deliveries_cres.count
      set ge_estimate_dispatch_deliveries_scans to ge_estimate_dispatch_deliveries_scans + ge_estimate_dispatch_deliveries_cres.scans
      set ge_estimate_dispatch_deliveries_work_v to ge_estimate_dispatch_deliveries_cres.remaining
      if ge_estimate_dispatch_deliveries_cres.exhausted == yes then
        set ge_estimate_dispatch_deliveries_exhausted to yes
      end
      set ge_estimate_dispatch_deliveries_i to ge_estimate_dispatch_deliveries_i + 1
    end
    if ge_estimate_dispatch_deliveries_total < ge_estimate_dispatch_deliveries_budget_v and ge_estimate_dispatch_deliveries_exhausted == no then
      let ge_estimate_dispatch_deliveries_tres = count_matching_handlers(ge_estimate_dispatch_deliveries_path[ge_estimate_dispatch_deliveries_tindex], ge_estimate_dispatch_deliveries_ev.type, "target", ge_estimate_dispatch_deliveries_work_v)
      set ge_estimate_dispatch_deliveries_total to ge_estimate_dispatch_deliveries_total + ge_estimate_dispatch_deliveries_tres.count
      set ge_estimate_dispatch_deliveries_scans to ge_estimate_dispatch_deliveries_scans + ge_estimate_dispatch_deliveries_tres.scans
      set ge_estimate_dispatch_deliveries_work_v to ge_estimate_dispatch_deliveries_tres.remaining
      if ge_estimate_dispatch_deliveries_tres.exhausted == yes then
        set ge_estimate_dispatch_deliveries_exhausted to yes
      end
    end
    let ge_estimate_dispatch_deliveries_bi = ge_estimate_dispatch_deliveries_tindex - 1
    while ge_estimate_dispatch_deliveries_bi >= 0 and ge_estimate_dispatch_deliveries_total < ge_estimate_dispatch_deliveries_budget_v and ge_estimate_dispatch_deliveries_exhausted == no
      let ge_estimate_dispatch_deliveries_bres = count_matching_handlers(ge_estimate_dispatch_deliveries_path[ge_estimate_dispatch_deliveries_bi], ge_estimate_dispatch_deliveries_ev.type, "bubble", ge_estimate_dispatch_deliveries_work_v)
      set ge_estimate_dispatch_deliveries_total to ge_estimate_dispatch_deliveries_total + ge_estimate_dispatch_deliveries_bres.count
      set ge_estimate_dispatch_deliveries_scans to ge_estimate_dispatch_deliveries_scans + ge_estimate_dispatch_deliveries_bres.scans
      set ge_estimate_dispatch_deliveries_work_v to ge_estimate_dispatch_deliveries_bres.remaining
      if ge_estimate_dispatch_deliveries_bres.exhausted == yes then
        set ge_estimate_dispatch_deliveries_exhausted to yes
      end
      set ge_estimate_dispatch_deliveries_bi to ge_estimate_dispatch_deliveries_bi - 1
    end
    if ge_estimate_dispatch_deliveries_total > ge_estimate_dispatch_deliveries_budget_v then
      set ge_estimate_dispatch_deliveries_total to ge_estimate_dispatch_deliveries_budget_v
    end
    give {estimate: ge_estimate_dispatch_deliveries_total, scans: ge_estimate_dispatch_deliveries_scans, exhausted: ge_estimate_dispatch_deliveries_exhausted, traversal: ge_estimate_dispatch_deliveries_traversal}
  end

  to dispatch(ge_dispatch_root, ge_dispatch_event)
    give dispatch_with_budget(ge_dispatch_root, ge_dispatch_event, max_deliveries_per_dispatch())
  end

  to dispatch_to(ge_dispatch_to_root, ge_dispatch_to_event, ge_dispatch_to_target_id)
    let ge_dispatch_to_ev = event_with_target(ge_dispatch_to_event, ge_dispatch_to_target_id)
    give dispatch(ge_dispatch_to_root, ge_dispatch_to_ev)
  end

  to dispatch_at(ge_dispatch_at_root, ge_dispatch_at_event, ge_dispatch_at_x, ge_dispatch_at_y)
    let ge_dispatch_at_ev = with_event_point(ge_dispatch_at_event, ge_dispatch_at_x, ge_dispatch_at_y)
    give dispatch(ge_dispatch_at_root, ge_dispatch_at_ev)
  end

  to dispatch_pointer(ge_dispatch_pointer_root, ge_dispatch_pointer_event, ge_dispatch_pointer_x, ge_dispatch_pointer_y)
    give dispatch_at(ge_dispatch_pointer_root, ge_dispatch_pointer_event, ge_dispatch_pointer_x, ge_dispatch_pointer_y)
  end

  to text_whitespace_codepoint(ge_text_whitespace_codepoint_cp)
    if ge_text_whitespace_codepoint_cp == 9 or ge_text_whitespace_codepoint_cp == 10 or ge_text_whitespace_codepoint_cp == 11 or ge_text_whitespace_codepoint_cp == 12 or ge_text_whitespace_codepoint_cp == 13 then
      give yes
    end
    if ge_text_whitespace_codepoint_cp == 32 or ge_text_whitespace_codepoint_cp == 133 or ge_text_whitespace_codepoint_cp == 160 or ge_text_whitespace_codepoint_cp == 5760 then
      give yes
    end
    if ge_text_whitespace_codepoint_cp >= 8192 and ge_text_whitespace_codepoint_cp <= 8202 then
      give yes
    end
    if ge_text_whitespace_codepoint_cp == 8232 or ge_text_whitespace_codepoint_cp == 8233 or ge_text_whitespace_codepoint_cp == 8239 or ge_text_whitespace_codepoint_cp == 8287 or ge_text_whitespace_codepoint_cp == 12288 then
      give yes
    end
    give no
  end

  to text_is_blank(ge_text_is_blank_value)
    if not (is_text(ge_text_is_blank_value)) then
      give yes
    end
    let ge_text_is_blank_clean = sanitize_text_value(ge_text_is_blank_value, max_text_length())
    if text.grapheme_count(ge_text_is_blank_clean) == 0 then
      give yes
    end
    let ge_text_is_blank_gs = text.graphemes(ge_text_is_blank_clean)
    let ge_text_is_blank_i = 0
    while ge_text_is_blank_i < length of ge_text_is_blank_gs
      let ge_text_is_blank_g = ge_text_is_blank_gs[ge_text_is_blank_i]
      let ge_text_is_blank_cp = utf8_char_codepoint(ge_text_is_blank_g)
      if not (text_whitespace_codepoint(ge_text_is_blank_cp)) then
        give no
      end
      set ge_text_is_blank_i to ge_text_is_blank_i + 1
    end
    give yes
  end

  to dispatch_key(ge_dispatch_key_root, ge_dispatch_key_event, ge_dispatch_key_focused_id)
    let ge_dispatch_key_ev = normalize_event(ge_dispatch_key_event)
    if not (is_text(ge_dispatch_key_focused_id)) then
      give dispatch_empty_result(event_with_target(ge_dispatch_key_ev, ""))
    end
    let ge_dispatch_key_clean_focus = sanitize_text_value(ge_dispatch_key_focused_id, max_text_length())
    if text_is_blank(ge_dispatch_key_clean_focus) then
      give dispatch_empty_result(event_with_target(ge_dispatch_key_ev, ""))
    end
    set ge_dispatch_key_ev to event_with_target(ge_dispatch_key_ev, ge_dispatch_key_clean_focus)
    give dispatch(ge_dispatch_key_root, ge_dispatch_key_ev)
  end

  to dispatch_many(ge_dispatch_many_root, ge_dispatch_many_events)
    let ge_dispatch_many_out = []
    if not (is_list(ge_dispatch_many_events)) then
      give ge_dispatch_many_out
    end
    let ge_dispatch_many_requested = length of ge_dispatch_many_events
    let ge_dispatch_many_count = ge_dispatch_many_requested
    let ge_dispatch_many_over = no
    if ge_dispatch_many_count > max_batch_events() then
      set ge_dispatch_many_count to max_batch_events()
      set ge_dispatch_many_over to yes
    end
    let ge_dispatch_many_i = 0
    let ge_dispatch_many_budget = max_batch_deliveries()
    let ge_dispatch_many_work = 0
    let ge_dispatch_many_active = yes
    let ge_dispatch_many_truncated = no
    let ge_dispatch_many_reason = ""
    while ge_dispatch_many_i < ge_dispatch_many_count and ge_dispatch_many_active == yes
      if ge_dispatch_many_budget <= 0 or ge_dispatch_many_work >= max_batch_work() then
        set ge_dispatch_many_active to no
        set ge_dispatch_many_truncated to yes
        set ge_dispatch_many_reason to "batch_budget"
      else
        let ge_dispatch_many_frame = {root: ge_dispatch_many_root, events: ge_dispatch_many_events, out: ge_dispatch_many_out, requested: ge_dispatch_many_requested, count: ge_dispatch_many_count, over: ge_dispatch_many_over, i: ge_dispatch_many_i, budget: ge_dispatch_many_budget, work: ge_dispatch_many_work, active: ge_dispatch_many_active, truncated: ge_dispatch_many_truncated, reason: ge_dispatch_many_reason}
        set dispatch_many_frames to push(dispatch_many_frames, ge_dispatch_many_frame)
        let ge_dispatch_many_res = nothing
        let ge_dispatch_many_call_ok = yes
        try
          set ge_dispatch_many_res to dispatch_with_budget(ge_dispatch_many_root, ge_dispatch_many_events[ge_dispatch_many_i], ge_dispatch_many_budget)
          set ge_dispatch_many_call_ok to yes
        catch ge_dispatch_many_err
          set ge_dispatch_many_call_ok to no
        end
        let ge_dispatch_many_frame_len = length of dispatch_many_frames
        let ge_dispatch_many_restore = dispatch_many_frames[ge_dispatch_many_frame_len - 1]
        set dispatch_many_frames to take(dispatch_many_frames, ge_dispatch_many_frame_len - 1)
        set ge_dispatch_many_root to ge_dispatch_many_restore.root
        set ge_dispatch_many_events to ge_dispatch_many_restore.events
        set ge_dispatch_many_out to ge_dispatch_many_restore.out
        set ge_dispatch_many_requested to ge_dispatch_many_restore.requested
        set ge_dispatch_many_count to ge_dispatch_many_restore.count
        set ge_dispatch_many_over to ge_dispatch_many_restore.over
        set ge_dispatch_many_i to ge_dispatch_many_restore.i
        set ge_dispatch_many_budget to ge_dispatch_many_restore.budget
        set ge_dispatch_many_work to ge_dispatch_many_restore.work
        set ge_dispatch_many_active to ge_dispatch_many_restore.active
        set ge_dispatch_many_truncated to ge_dispatch_many_restore.truncated
        set ge_dispatch_many_reason to ge_dispatch_many_restore.reason
        if ge_dispatch_many_call_ok == no then
          give 1 / 0
        end
        set ge_dispatch_many_out to push(ge_dispatch_many_out, ge_dispatch_many_res)
        let ge_dispatch_many_used = ge_dispatch_many_res.delivered_count
        if ge_dispatch_many_used > ge_dispatch_many_budget then
          set ge_dispatch_many_used to ge_dispatch_many_budget
        end
        set ge_dispatch_many_budget to ge_dispatch_many_budget - ge_dispatch_many_used
        let ge_dispatch_many_spent = runtime_guard.last_work
        if ge_dispatch_many_spent < 1 + ge_dispatch_many_used then
          set ge_dispatch_many_spent to 1 + ge_dispatch_many_used
        end
        set ge_dispatch_many_work to ge_dispatch_many_work + ge_dispatch_many_spent
        set ge_dispatch_many_i to ge_dispatch_many_i + 1
      end
    end
    if ge_dispatch_many_over == yes and ge_dispatch_many_truncated == no then
      set ge_dispatch_many_truncated to yes
      set ge_dispatch_many_reason to "batch_events"
    end
    if ge_dispatch_many_truncated == yes then
      set ge_dispatch_many_out to push(ge_dispatch_many_out, {op: "truncated", reason: ge_dispatch_many_reason, emitted: ge_dispatch_many_i, requested: ge_dispatch_many_requested, truncated: yes})
    end
    give ge_dispatch_many_out
  end

  // ---------------------------------------------------------------------------
  // TUI, rbos framebuffer, and WASM target adapters
  // ---------------------------------------------------------------------------

  to sanitize_line_text(ge_sanitize_line_text_value)
    give sanitize_text_value(ge_sanitize_line_text_value, max_text_length())
  end

  to sanitize_label_text(ge_sanitize_label_text_value)
    let ge_sanitize_label_text_s = sanitize_text_value(ge_sanitize_label_text_value, max_text_length())
    set ge_sanitize_label_text_s to text.replace(ge_sanitize_label_text_s, "\\", " ")
    set ge_sanitize_label_text_s to text.replace(ge_sanitize_label_text_s, "\"", " ")
    give sanitize_line_text(ge_sanitize_label_text_s)
  end

  to target_label(ge_target_label_target)
    if is_text(ge_target_label_target) then
      let ge_target_label_clean = sanitize_label_text(ge_target_label_target)
      if text.grapheme_count(ge_target_label_clean) > 0 then
        give ge_target_label_clean
      end
    end
    give "none"
  end

  to tui_event_line(ge_tui_event_line_event)
    let ge_tui_event_line_ev = normalize_event(ge_tui_event_line_event)
    let ge_tui_event_line_tgt = target_label(ge_tui_event_line_ev.target)
    let ge_tui_event_line_etype = sanitize_label_text(ge_tui_event_line_ev.type)
    if is_pointer_type(ge_tui_event_line_ev.type) then
      give sanitize_line_text(ge_tui_event_line_etype + " (" + to_text(ge_tui_event_line_ev.x) + "," + to_text(ge_tui_event_line_ev.y) + ") -> " + ge_tui_event_line_tgt)
    end
    if is_key_type(ge_tui_event_line_ev.type) then
      let ge_tui_event_line_key = sanitize_label_text(ge_tui_event_line_ev.key)
      give sanitize_line_text(ge_tui_event_line_etype + " key=\"" + ge_tui_event_line_key + "\" -> " + ge_tui_event_line_tgt)
    end
    give sanitize_line_text(ge_tui_event_line_etype + " -> " + ge_tui_event_line_tgt)
  end

  to yesno_label(ge_yesno_label_value)
    if ge_yesno_label_value == yes then
      give "yes"
    end
    give "no"
  end

  to valid_dispatch_phase_name(ge_valid_dispatch_phase_name_phase)
    if not (is_text(ge_valid_dispatch_phase_name_phase)) then
      give no
    end
    if ge_valid_dispatch_phase_name_phase == "capture" or ge_valid_dispatch_phase_name_phase == "bubble" or ge_valid_dispatch_phase_name_phase == "target" then
      give yes
    end
    give no
  end

  to valid_delivered_item(ge_valid_delivered_item_item)
    if not (is_record(ge_valid_delivered_item_item)) then
      give no
    end
    if not (valid_dispatch_phase_name(ge_valid_delivered_item_item.phase)) then
      give no
    end
    if not (is_text(ge_valid_delivered_item_item.node_id) and is_text(ge_valid_delivered_item_item.handler_id)) then
      give no
    end
    if not (is_finite_number(ge_valid_delivered_item_item.order)) then
      give no
    end
    if ge_valid_delivered_item_item.order < 0 then
      give no
    end
    give yes
  end

  to truncate_tui_line(ge_truncate_tui_line_value, ge_truncate_tui_line_limit)
    if not (is_text(ge_truncate_tui_line_value)) then
      give ""
    end
    let ge_truncate_tui_line_lim = ge_truncate_tui_line_limit
    if not (is_finite_number(ge_truncate_tui_line_lim)) then
      set ge_truncate_tui_line_lim to max_tui_line_length()
    end
    set ge_truncate_tui_line_lim to floor(ge_truncate_tui_line_lim)
    if ge_truncate_tui_line_lim < 0 then
      set ge_truncate_tui_line_lim to 0
    end
    let ge_truncate_tui_line_total = text.length(ge_truncate_tui_line_value)
    if ge_truncate_tui_line_total <= 0 then
      give ""
    end
    let ge_truncate_tui_line_scan = ge_truncate_tui_line_total
    if ge_truncate_tui_line_scan > max_clamp_scan_codepoints() then
      set ge_truncate_tui_line_scan to max_clamp_scan_codepoints()
    end
    let ge_truncate_tui_line_probe = text.slice(ge_truncate_tui_line_value, 0, ge_truncate_tui_line_scan)
    let ge_truncate_tui_line_gs = text.graphemes(ge_truncate_tui_line_probe)
    if length of ge_truncate_tui_line_gs <= ge_truncate_tui_line_lim then
      if ge_truncate_tui_line_scan >= ge_truncate_tui_line_total then
        give cap_text_codepoints(ge_truncate_tui_line_value, ge_truncate_tui_line_lim)
      end
      give cap_text_codepoints(join(ge_truncate_tui_line_gs, ""), ge_truncate_tui_line_lim)
    end
    if ge_truncate_tui_line_lim <= 3 then
      give cap_text_codepoints(join(take(ge_truncate_tui_line_gs, ge_truncate_tui_line_lim), ""), ge_truncate_tui_line_lim)
    end
    give cap_text_codepoints(join(take(ge_truncate_tui_line_gs, ge_truncate_tui_line_lim - 3), "") + "...", ge_truncate_tui_line_lim)
  end

  to append_tui_bounded_line(ge_append_tui_bounded_line_lines, ge_append_tui_bounded_line_line, ge_append_tui_bounded_line_used, ge_append_tui_bounded_line_limit)
    let ge_append_tui_bounded_line_clean = truncate_tui_line(ge_append_tui_bounded_line_line, max_tui_line_length())
    let ge_append_tui_bounded_line_graphemes = text.grapheme_count(ge_append_tui_bounded_line_clean)
    let ge_append_tui_bounded_line_len = text.length(ge_append_tui_bounded_line_clean)
    if ge_append_tui_bounded_line_len < ge_append_tui_bounded_line_graphemes then
      set ge_append_tui_bounded_line_len to ge_append_tui_bounded_line_graphemes
    end
    let ge_append_tui_bounded_line_used_v = ge_append_tui_bounded_line_used
    if not (is_finite_number(ge_append_tui_bounded_line_used_v)) or ge_append_tui_bounded_line_used_v < 0 then
      set ge_append_tui_bounded_line_used_v to 0
    end
    let ge_append_tui_bounded_line_limit_v = sanitize_whole(ge_append_tui_bounded_line_limit, max_tui_batch_chars(), 0, max_tui_batch_chars())
    let ge_append_tui_bounded_line_sep = 0
    if length of ge_append_tui_bounded_line_lines > 0 then
      set ge_append_tui_bounded_line_sep to 1
    end
    if ge_append_tui_bounded_line_used_v + ge_append_tui_bounded_line_sep + ge_append_tui_bounded_line_len > ge_append_tui_bounded_line_limit_v then
      give {lines: ge_append_tui_bounded_line_lines, used: ge_append_tui_bounded_line_used_v, added: no}
    end
    give {lines: push(ge_append_tui_bounded_line_lines, ge_append_tui_bounded_line_clean), used: ge_append_tui_bounded_line_used_v + ge_append_tui_bounded_line_sep + ge_append_tui_bounded_line_len, added: yes}
  end

  to render_tui_dispatch_bounded(ge_render_tui_dispatch_bounded_result, ge_render_tui_dispatch_bounded_budget)
    let ge_render_tui_dispatch_bounded_empty = {text: "", used: 0, truncated: no, reason: ""}
    if not (is_record(ge_render_tui_dispatch_bounded_result)) then
      give ge_render_tui_dispatch_bounded_empty
    end
    if not (is_record(ge_render_tui_dispatch_bounded_result.event)) then
      give ge_render_tui_dispatch_bounded_empty
    end
    let ge_render_tui_dispatch_bounded_limit = sanitize_whole(ge_render_tui_dispatch_bounded_budget, max_tui_dispatch_chars(), 0, max_tui_batch_chars())
    let ge_render_tui_dispatch_bounded_content_limit = ge_render_tui_dispatch_bounded_limit - 96
    if ge_render_tui_dispatch_bounded_content_limit < 0 then
      set ge_render_tui_dispatch_bounded_content_limit to ge_render_tui_dispatch_bounded_limit
    end
    let ge_render_tui_dispatch_bounded_lines = []
    let ge_render_tui_dispatch_bounded_used = 0
    let ge_render_tui_dispatch_bounded_truncated = no
    let ge_render_tui_dispatch_bounded_reason = ""
    let ge_render_tui_dispatch_bounded_line_event = ge_render_tui_dispatch_bounded_result.event
    if is_text(ge_render_tui_dispatch_bounded_result.target_id) then
      let ge_render_tui_dispatch_bounded_tgt = sanitize_text_value(ge_render_tui_dispatch_bounded_result.target_id, max_text_length())
      if text.grapheme_count(ge_render_tui_dispatch_bounded_tgt) > 0 then
        set ge_render_tui_dispatch_bounded_line_event to event_with_target(ge_render_tui_dispatch_bounded_result.event, ge_render_tui_dispatch_bounded_tgt)
      end
    end
    let ge_render_tui_dispatch_bounded_event_line = "event " + tui_event_line(ge_render_tui_dispatch_bounded_line_event)
    let ge_render_tui_dispatch_bounded_app_e = append_tui_bounded_line(ge_render_tui_dispatch_bounded_lines, ge_render_tui_dispatch_bounded_event_line, ge_render_tui_dispatch_bounded_used, ge_render_tui_dispatch_bounded_content_limit)
    set ge_render_tui_dispatch_bounded_lines to ge_render_tui_dispatch_bounded_app_e.lines
    set ge_render_tui_dispatch_bounded_used to ge_render_tui_dispatch_bounded_app_e.used
    if ge_render_tui_dispatch_bounded_app_e.added == no then
      set ge_render_tui_dispatch_bounded_truncated to yes
      set ge_render_tui_dispatch_bounded_reason to "output_budget"
    end
    let ge_render_tui_dispatch_bounded_delivered = ge_render_tui_dispatch_bounded_result.delivered
    let ge_render_tui_dispatch_bounded_valid_count = 0
    let ge_render_tui_dispatch_bounded_rendered = 0
    let ge_render_tui_dispatch_bounded_raw_len = 0
    let ge_render_tui_dispatch_bounded_delivered_malformed = no
    if is_list(ge_render_tui_dispatch_bounded_delivered) then
      set ge_render_tui_dispatch_bounded_raw_len to length of ge_render_tui_dispatch_bounded_delivered
      let ge_render_tui_dispatch_bounded_scan_limit = ge_render_tui_dispatch_bounded_raw_len
      if ge_render_tui_dispatch_bounded_scan_limit > max_deliveries_per_dispatch() then
        set ge_render_tui_dispatch_bounded_scan_limit to max_deliveries_per_dispatch()
      end
      let ge_render_tui_dispatch_bounded_i = 0
      while ge_render_tui_dispatch_bounded_i < ge_render_tui_dispatch_bounded_scan_limit
        let ge_render_tui_dispatch_bounded_d = ge_render_tui_dispatch_bounded_delivered[ge_render_tui_dispatch_bounded_i]
        if valid_delivered_item(ge_render_tui_dispatch_bounded_d) then
          set ge_render_tui_dispatch_bounded_valid_count to ge_render_tui_dispatch_bounded_valid_count + 1
          if ge_render_tui_dispatch_bounded_rendered < max_tui_render_deliveries() and ge_render_tui_dispatch_bounded_truncated == no then
            let ge_render_tui_dispatch_bounded_hid = sanitize_text_value(ge_render_tui_dispatch_bounded_d.handler_id, max_text_length())
            let ge_render_tui_dispatch_bounded_nid = sanitize_text_value(ge_render_tui_dispatch_bounded_d.node_id, max_text_length())
            let ge_render_tui_dispatch_bounded_suffix = ""
            if text.grapheme_count(ge_render_tui_dispatch_bounded_hid) > 0 then
              set ge_render_tui_dispatch_bounded_suffix to ":" + ge_render_tui_dispatch_bounded_hid
            end
            let ge_render_tui_dispatch_bounded_dline = "  " + ge_render_tui_dispatch_bounded_d.phase + ":" + ge_render_tui_dispatch_bounded_nid + ge_render_tui_dispatch_bounded_suffix
            let ge_render_tui_dispatch_bounded_app_d = append_tui_bounded_line(ge_render_tui_dispatch_bounded_lines, ge_render_tui_dispatch_bounded_dline, ge_render_tui_dispatch_bounded_used, ge_render_tui_dispatch_bounded_content_limit)
            if ge_render_tui_dispatch_bounded_app_d.added == yes then
              set ge_render_tui_dispatch_bounded_lines to ge_render_tui_dispatch_bounded_app_d.lines
              set ge_render_tui_dispatch_bounded_used to ge_render_tui_dispatch_bounded_app_d.used
              set ge_render_tui_dispatch_bounded_rendered to ge_render_tui_dispatch_bounded_rendered + 1
            else
              set ge_render_tui_dispatch_bounded_truncated to yes
              if ge_render_tui_dispatch_bounded_reason == "" then
                set ge_render_tui_dispatch_bounded_reason to "output_budget"
              end
            end
          else
            set ge_render_tui_dispatch_bounded_truncated to yes
            if ge_render_tui_dispatch_bounded_reason == "" then
              if ge_render_tui_dispatch_bounded_rendered >= max_tui_render_deliveries() then
                set ge_render_tui_dispatch_bounded_reason to "delivery_budget"
              else
                set ge_render_tui_dispatch_bounded_reason to "output_budget"
              end
            end
          end
        end
        set ge_render_tui_dispatch_bounded_i to ge_render_tui_dispatch_bounded_i + 1
      end
    else
      if not (ge_render_tui_dispatch_bounded_delivered is nothing) then
        set ge_render_tui_dispatch_bounded_delivered_malformed to yes
      end
    end
    let ge_render_tui_dispatch_bounded_dcount = ge_render_tui_dispatch_bounded_valid_count
    let ge_render_tui_dispatch_bounded_claimed_raw = ge_render_tui_dispatch_bounded_result.delivered_count
    let ge_render_tui_dispatch_bounded_claimed = sanitize_whole(ge_render_tui_dispatch_bounded_claimed_raw, 0, 0, max_deliveries_per_dispatch())
    let ge_render_tui_dispatch_bounded_untrusted = no
    if ge_render_tui_dispatch_bounded_claimed != ge_render_tui_dispatch_bounded_valid_count then
      set ge_render_tui_dispatch_bounded_untrusted to yes
    end
    if ge_render_tui_dispatch_bounded_raw_len > max_deliveries_per_dispatch() or ge_render_tui_dispatch_bounded_raw_len != ge_render_tui_dispatch_bounded_valid_count then
      set ge_render_tui_dispatch_bounded_untrusted to yes
    end
    if not (is_number(ge_render_tui_dispatch_bounded_claimed_raw)) then
      set ge_render_tui_dispatch_bounded_untrusted to yes
    else
      if not (is_finite_number(ge_render_tui_dispatch_bounded_claimed_raw)) or ge_render_tui_dispatch_bounded_claimed_raw > max_deliveries_per_dispatch() or ge_render_tui_dispatch_bounded_claimed_raw < 0 or ge_render_tui_dispatch_bounded_claimed_raw != floor(ge_render_tui_dispatch_bounded_claimed_raw) then
        set ge_render_tui_dispatch_bounded_untrusted to yes
      end
    end
    if ge_render_tui_dispatch_bounded_delivered_malformed == yes then
      set ge_render_tui_dispatch_bounded_untrusted to yes
    end
    let ge_render_tui_dispatch_bounded_footer = "result stopped=" + yesno_label(ge_render_tui_dispatch_bounded_result.stopped) + " default_prevented=" + yesno_label(ge_render_tui_dispatch_bounded_result.default_prevented) + " handled=" + yesno_label(ge_render_tui_dispatch_bounded_result.handled) + " delivered=" + to_text(ge_render_tui_dispatch_bounded_dcount)
    if ge_render_tui_dispatch_bounded_untrusted == yes then
      set ge_render_tui_dispatch_bounded_footer to ge_render_tui_dispatch_bounded_footer + " untrusted=yes"
    end
    let ge_render_tui_dispatch_bounded_app_f = append_tui_bounded_line(ge_render_tui_dispatch_bounded_lines, ge_render_tui_dispatch_bounded_footer, ge_render_tui_dispatch_bounded_used, ge_render_tui_dispatch_bounded_limit)
    set ge_render_tui_dispatch_bounded_lines to ge_render_tui_dispatch_bounded_app_f.lines
    set ge_render_tui_dispatch_bounded_used to ge_render_tui_dispatch_bounded_app_f.used
    if ge_render_tui_dispatch_bounded_app_f.added == no then
      set ge_render_tui_dispatch_bounded_truncated to yes
      if ge_render_tui_dispatch_bounded_reason == "" then
        set ge_render_tui_dispatch_bounded_reason to "output_budget"
      end
    end
    if ge_render_tui_dispatch_bounded_truncated == yes then
      if ge_render_tui_dispatch_bounded_reason == "" then
        set ge_render_tui_dispatch_bounded_reason to "output_budget"
      end
      let ge_render_tui_dispatch_bounded_marker = "truncated reason=" + ge_render_tui_dispatch_bounded_reason + " rendered=" + to_text(ge_render_tui_dispatch_bounded_rendered)
      let ge_render_tui_dispatch_bounded_app_m = append_tui_bounded_line(ge_render_tui_dispatch_bounded_lines, ge_render_tui_dispatch_bounded_marker, ge_render_tui_dispatch_bounded_used, ge_render_tui_dispatch_bounded_limit)
      if ge_render_tui_dispatch_bounded_app_m.added == yes then
        set ge_render_tui_dispatch_bounded_lines to ge_render_tui_dispatch_bounded_app_m.lines
        set ge_render_tui_dispatch_bounded_used to ge_render_tui_dispatch_bounded_app_m.used
      end
    end
    give {text: join(ge_render_tui_dispatch_bounded_lines, "\n"), used: ge_render_tui_dispatch_bounded_used, truncated: ge_render_tui_dispatch_bounded_truncated, reason: ge_render_tui_dispatch_bounded_reason}
  end

  to render_tui_dispatch(ge_render_tui_dispatch_result)
    let ge_render_tui_dispatch_bounded_res = render_tui_dispatch_bounded(ge_render_tui_dispatch_result, max_tui_dispatch_chars())
    give ge_render_tui_dispatch_bounded_res.text
  end

  to render_tui_dispatch_many(ge_render_tui_dispatch_many_results)
    let ge_render_tui_dispatch_many_out = []
    if not (is_list(ge_render_tui_dispatch_many_results)) then
      give ""
    end
    let ge_render_tui_dispatch_many_requested = length of ge_render_tui_dispatch_many_results
    let ge_render_tui_dispatch_many_limit = ge_render_tui_dispatch_many_requested
    let ge_render_tui_dispatch_many_over = no
    if ge_render_tui_dispatch_many_limit > max_batch_events() then
      set ge_render_tui_dispatch_many_limit to max_batch_events()
      set ge_render_tui_dispatch_many_over to yes
    end
    let ge_render_tui_dispatch_many_limit_budget = max_tui_batch_chars()
    let ge_render_tui_dispatch_many_content_budget = ge_render_tui_dispatch_many_limit_budget - 96
    if ge_render_tui_dispatch_many_content_budget < 0 then
      set ge_render_tui_dispatch_many_content_budget to 0
    end
    let ge_render_tui_dispatch_many_used = 0
    let ge_render_tui_dispatch_many_i = 0
    let ge_render_tui_dispatch_many_truncated = no
    let ge_render_tui_dispatch_many_reason = ""
    while ge_render_tui_dispatch_many_i < ge_render_tui_dispatch_many_limit and ge_render_tui_dispatch_many_truncated == no
      let ge_render_tui_dispatch_many_sep = 0
      if length of ge_render_tui_dispatch_many_out > 0 then
        set ge_render_tui_dispatch_many_sep to 1
      end
      let ge_render_tui_dispatch_many_remaining = ge_render_tui_dispatch_many_content_budget - ge_render_tui_dispatch_many_used - ge_render_tui_dispatch_many_sep
      if ge_render_tui_dispatch_many_remaining < 32 then
        set ge_render_tui_dispatch_many_truncated to yes
        set ge_render_tui_dispatch_many_reason to "batch_budget"
      else
        let ge_render_tui_dispatch_many_sub_budget = max_tui_dispatch_chars()
        if ge_render_tui_dispatch_many_sub_budget > ge_render_tui_dispatch_many_remaining then
          set ge_render_tui_dispatch_many_sub_budget to ge_render_tui_dispatch_many_remaining
        end
        let ge_render_tui_dispatch_many_rendered = render_tui_dispatch_bounded(ge_render_tui_dispatch_many_results[ge_render_tui_dispatch_many_i], ge_render_tui_dispatch_many_sub_budget)
        if ge_render_tui_dispatch_many_rendered.used <= 0 or not (is_text(ge_render_tui_dispatch_many_rendered.text)) or text.length(ge_render_tui_dispatch_many_rendered.text) == 0 then
          set ge_render_tui_dispatch_many_truncated to yes
          set ge_render_tui_dispatch_many_reason to "batch_budget"
        else
          if ge_render_tui_dispatch_many_used + ge_render_tui_dispatch_many_sep + ge_render_tui_dispatch_many_rendered.used <= ge_render_tui_dispatch_many_content_budget then
            set ge_render_tui_dispatch_many_out to push(ge_render_tui_dispatch_many_out, ge_render_tui_dispatch_many_rendered.text)
            set ge_render_tui_dispatch_many_used to ge_render_tui_dispatch_many_used + ge_render_tui_dispatch_many_sep + ge_render_tui_dispatch_many_rendered.used
            set ge_render_tui_dispatch_many_i to ge_render_tui_dispatch_many_i + 1
            if ge_render_tui_dispatch_many_rendered.truncated == yes and ge_render_tui_dispatch_many_rendered.reason == "output_budget" then
              set ge_render_tui_dispatch_many_truncated to yes
              set ge_render_tui_dispatch_many_reason to "batch_budget"
            end
          else
            set ge_render_tui_dispatch_many_truncated to yes
            set ge_render_tui_dispatch_many_reason to "batch_budget"
          end
        end
      end
    end
    if ge_render_tui_dispatch_many_over == yes and ge_render_tui_dispatch_many_truncated == no then
      set ge_render_tui_dispatch_many_truncated to yes
      set ge_render_tui_dispatch_many_reason to "batch_events"
    end
    if ge_render_tui_dispatch_many_truncated == yes then
      let ge_render_tui_dispatch_many_marker = truncate_tui_line("truncated reason=" + ge_render_tui_dispatch_many_reason + " emitted=" + to_text(ge_render_tui_dispatch_many_i), max_tui_line_length())
      let ge_render_tui_dispatch_many_msep = 0
      if length of ge_render_tui_dispatch_many_out > 0 then
        set ge_render_tui_dispatch_many_msep to 1
      end
      let ge_render_tui_dispatch_many_mlen = text.length(ge_render_tui_dispatch_many_marker)
      if ge_render_tui_dispatch_many_mlen < text.grapheme_count(ge_render_tui_dispatch_many_marker) then
        set ge_render_tui_dispatch_many_mlen to text.grapheme_count(ge_render_tui_dispatch_many_marker)
      end
      if ge_render_tui_dispatch_many_used + ge_render_tui_dispatch_many_msep + ge_render_tui_dispatch_many_mlen <= ge_render_tui_dispatch_many_limit_budget then
        set ge_render_tui_dispatch_many_out to push(ge_render_tui_dispatch_many_out, ge_render_tui_dispatch_many_marker)
        set ge_render_tui_dispatch_many_used to ge_render_tui_dispatch_many_used + ge_render_tui_dispatch_many_msep + ge_render_tui_dispatch_many_mlen
      end
    end
    if length of ge_render_tui_dispatch_many_out == 0 then
      give ""
    end
    give join(ge_render_tui_dispatch_many_out, "\n")
  end

  to is_hex_digit(ge_is_hex_digit_value)
    if not (is_text(ge_is_hex_digit_value)) then
      give no
    end
    if ge_is_hex_digit_value == "0" or ge_is_hex_digit_value == "1" or ge_is_hex_digit_value == "2" or ge_is_hex_digit_value == "3" or ge_is_hex_digit_value == "4" then
      give yes
    end
    if ge_is_hex_digit_value == "5" or ge_is_hex_digit_value == "6" or ge_is_hex_digit_value == "7" or ge_is_hex_digit_value == "8" or ge_is_hex_digit_value == "9" then
      give yes
    end
    if ge_is_hex_digit_value == "a" or ge_is_hex_digit_value == "b" or ge_is_hex_digit_value == "c" or ge_is_hex_digit_value == "d" or ge_is_hex_digit_value == "e" or ge_is_hex_digit_value == "f" then
      give yes
    end
    if ge_is_hex_digit_value == "A" or ge_is_hex_digit_value == "B" or ge_is_hex_digit_value == "C" or ge_is_hex_digit_value == "D" or ge_is_hex_digit_value == "E" or ge_is_hex_digit_value == "F" then
      give yes
    end
    give no
  end

  to is_valid_color_token(ge_is_valid_color_token_value)
    if not (is_text(ge_is_valid_color_token_value)) then
      give no
    end
    let ge_is_valid_color_token_clean = sanitize_text_value(ge_is_valid_color_token_value, max_token_length())
    let ge_is_valid_color_token_gs = text.graphemes(ge_is_valid_color_token_clean)
    let ge_is_valid_color_token_len = length of ge_is_valid_color_token_gs
    if ge_is_valid_color_token_len != 4 and ge_is_valid_color_token_len != 5 and ge_is_valid_color_token_len != 7 and ge_is_valid_color_token_len != 9 then
      give no
    end
    if ge_is_valid_color_token_gs[0] != "#" then
      give no
    end
    let ge_is_valid_color_token_i = 1
    while ge_is_valid_color_token_i < ge_is_valid_color_token_len
      if not (is_hex_digit(ge_is_valid_color_token_gs[ge_is_valid_color_token_i])) then
        give no
      end
      set ge_is_valid_color_token_i to ge_is_valid_color_token_i + 1
    end
    give yes
  end

  to color_or(ge_color_or_value, ge_color_or_fallback)
    if is_valid_color_token(ge_color_or_value) then
      give sanitize_text_value(ge_color_or_value, max_token_length())
    end
    if is_text(ge_color_or_fallback) then
      let ge_color_or_fb = sanitize_text_value(ge_color_or_fallback, max_token_length())
      if text.grapheme_count(ge_color_or_fb) == 0 then
        give ""
      end
      if is_valid_color_token(ge_color_or_fb) then
        give ge_color_or_fb
      end
    end
    give "#000000"
  end

  to sanitize_overlay_layout(ge_sanitize_overlay_layout_layout)
    let ge_sanitize_overlay_layout_src = ge_sanitize_overlay_layout_layout
    if not (is_record(ge_sanitize_overlay_layout_src)) then
      set ge_sanitize_overlay_layout_src to {}
    end
    let ge_sanitize_overlay_layout_ox = sanitize_whole(ge_sanitize_overlay_layout_src.x, 0, 0 - max_coord(), max_coord())
    let ge_sanitize_overlay_layout_oy = sanitize_whole(ge_sanitize_overlay_layout_src.y, 0, 0 - max_coord(), max_coord())
    let ge_sanitize_overlay_layout_ow = sanitize_whole(ge_sanitize_overlay_layout_src.width, 320, 0, 4096)
    let ge_sanitize_overlay_layout_oh = sanitize_whole(ge_sanitize_overlay_layout_src.height, 200, 0, 4096)
    let ge_sanitize_overlay_layout_pad = sanitize_whole(ge_sanitize_overlay_layout_src.padding, 4, 0, 64)
    let ge_sanitize_overlay_layout_border = sanitize_whole(ge_sanitize_overlay_layout_src.border, 1, 0, 8)
    let ge_sanitize_overlay_layout_marker = sanitize_whole(ge_sanitize_overlay_layout_src.marker_size, 5, 0, 64)
    let ge_sanitize_overlay_layout_show_bg = yes
    if ge_sanitize_overlay_layout_src.show_background == no then
      set ge_sanitize_overlay_layout_show_bg to no
    end
    let ge_sanitize_overlay_layout_bg = color_or(ge_sanitize_overlay_layout_src.background, "#101418")
    let ge_sanitize_overlay_layout_hit_color = color_or(ge_sanitize_overlay_layout_src.hit_color, "")
    if text.grapheme_count(ge_sanitize_overlay_layout_hit_color) == 0 then
      set ge_sanitize_overlay_layout_hit_color to color_or(ge_sanitize_overlay_layout_src.target_color, "#2b6cb0")
    end
    let ge_sanitize_overlay_layout_capture_color = color_or(ge_sanitize_overlay_layout_src.capture_color, "#f6ad55")
    let ge_sanitize_overlay_layout_bubble_color = color_or(ge_sanitize_overlay_layout_src.bubble_color, "#4fd1c5")
    let ge_sanitize_overlay_layout_text_color = color_or(ge_sanitize_overlay_layout_src.text_color, "#e6edf3")
    give {x: ge_sanitize_overlay_layout_ox, y: ge_sanitize_overlay_layout_oy, width: ge_sanitize_overlay_layout_ow, height: ge_sanitize_overlay_layout_oh, padding: ge_sanitize_overlay_layout_pad, border: ge_sanitize_overlay_layout_border, marker_size: ge_sanitize_overlay_layout_marker, show_background: ge_sanitize_overlay_layout_show_bg, bg: ge_sanitize_overlay_layout_bg, hit_color: ge_sanitize_overlay_layout_hit_color, capture_color: ge_sanitize_overlay_layout_capture_color, bubble_color: ge_sanitize_overlay_layout_bubble_color, text_color: ge_sanitize_overlay_layout_text_color}
  end

  to intersect_raw_rect(ge_intersect_raw_rect_x, ge_intersect_raw_rect_y, ge_intersect_raw_rect_w, ge_intersect_raw_rect_h, ge_intersect_raw_rect_clip)
    let ge_intersect_raw_rect_empty = {x: 0, y: 0, width: 0, height: 0}
    if not (is_finite_number(ge_intersect_raw_rect_x)) or not (is_finite_number(ge_intersect_raw_rect_y)) then
      give ge_intersect_raw_rect_empty
    end
    if not (is_finite_number(ge_intersect_raw_rect_w)) or not (is_finite_number(ge_intersect_raw_rect_h)) then
      give ge_intersect_raw_rect_empty
    end
    if ge_intersect_raw_rect_w <= 0 or ge_intersect_raw_rect_h <= 0 then
      give ge_intersect_raw_rect_empty
    end
    let ge_intersect_raw_rect_c = sanitize_rect(ge_intersect_raw_rect_clip)
    if ge_intersect_raw_rect_c.width <= 0 or ge_intersect_raw_rect_c.height <= 0 then
      give ge_intersect_raw_rect_empty
    end
    let ge_intersect_raw_rect_left = ge_intersect_raw_rect_x
    if ge_intersect_raw_rect_c.x > ge_intersect_raw_rect_left then
      set ge_intersect_raw_rect_left to ge_intersect_raw_rect_c.x
    end
    let ge_intersect_raw_rect_top = ge_intersect_raw_rect_y
    if ge_intersect_raw_rect_c.y > ge_intersect_raw_rect_top then
      set ge_intersect_raw_rect_top to ge_intersect_raw_rect_c.y
    end
    let ge_intersect_raw_rect_right = ge_intersect_raw_rect_x + ge_intersect_raw_rect_w
    if ge_intersect_raw_rect_c.x + ge_intersect_raw_rect_c.width < ge_intersect_raw_rect_right then
      set ge_intersect_raw_rect_right to ge_intersect_raw_rect_c.x + ge_intersect_raw_rect_c.width
    end
    let ge_intersect_raw_rect_bottom = ge_intersect_raw_rect_y + ge_intersect_raw_rect_h
    if ge_intersect_raw_rect_c.y + ge_intersect_raw_rect_c.height < ge_intersect_raw_rect_bottom then
      set ge_intersect_raw_rect_bottom to ge_intersect_raw_rect_c.y + ge_intersect_raw_rect_c.height
    end
    let ge_intersect_raw_rect_rw = ge_intersect_raw_rect_right - ge_intersect_raw_rect_left
    let ge_intersect_raw_rect_rh = ge_intersect_raw_rect_bottom - ge_intersect_raw_rect_top
    if ge_intersect_raw_rect_rw <= 0 or ge_intersect_raw_rect_rh <= 0 then
      give ge_intersect_raw_rect_empty
    end
    give {x: ge_intersect_raw_rect_left, y: ge_intersect_raw_rect_top, width: ge_intersect_raw_rect_rw, height: ge_intersect_raw_rect_rh}
  end

  to append_outline(ge_append_outline_cmds, ge_append_outline_rect, ge_append_outline_color, ge_append_outline_border, ge_append_outline_offset_x, ge_append_outline_offset_y, ge_append_outline_frame_rect)
    let ge_append_outline_r = sanitize_rect(ge_append_outline_rect)
    if ge_append_outline_r.width <= 0 or ge_append_outline_r.height <= 0 then
      give ge_append_outline_cmds
    end
    if ge_append_outline_border <= 0 then
      give ge_append_outline_cmds
    end
    let ge_append_outline_moved_x = ge_append_outline_r.x + ge_append_outline_offset_x
    let ge_append_outline_moved_y = ge_append_outline_r.y + ge_append_outline_offset_y
    let ge_append_outline_clipped = intersect_raw_rect(ge_append_outline_moved_x, ge_append_outline_moved_y, ge_append_outline_r.width, ge_append_outline_r.height, ge_append_outline_frame_rect)
    if ge_append_outline_clipped.width <= 0 or ge_append_outline_clipped.height <= 0 then
      give ge_append_outline_cmds
    end
    let ge_append_outline_out = ge_append_outline_cmds
    let ge_append_outline_b = ge_append_outline_border
    if ge_append_outline_b * 2 > ge_append_outline_clipped.height then
      set ge_append_outline_b to floor(ge_append_outline_clipped.height / 2)
    end
    if ge_append_outline_b * 2 > ge_append_outline_clipped.width then
      let ge_append_outline_b2 = floor(ge_append_outline_clipped.width / 2)
      if ge_append_outline_b2 < ge_append_outline_b then
        set ge_append_outline_b to ge_append_outline_b2
      end
    end
    if ge_append_outline_b <= 0 then
      give ge_append_outline_out
    end
    set ge_append_outline_out to push(ge_append_outline_out, {op: "fill_rect", x: ge_append_outline_clipped.x, y: ge_append_outline_clipped.y, width: ge_append_outline_clipped.width, height: ge_append_outline_b, color: ge_append_outline_color})
    set ge_append_outline_out to push(ge_append_outline_out, {op: "fill_rect", x: ge_append_outline_clipped.x, y: ge_append_outline_clipped.y + ge_append_outline_clipped.height - ge_append_outline_b, width: ge_append_outline_clipped.width, height: ge_append_outline_b, color: ge_append_outline_color})
    let ge_append_outline_mid_h = ge_append_outline_clipped.height - ge_append_outline_b * 2
    if ge_append_outline_mid_h > 0 then
      set ge_append_outline_out to push(ge_append_outline_out, {op: "fill_rect", x: ge_append_outline_clipped.x, y: ge_append_outline_clipped.y + ge_append_outline_b, width: ge_append_outline_b, height: ge_append_outline_mid_h, color: ge_append_outline_color})
      set ge_append_outline_out to push(ge_append_outline_out, {op: "fill_rect", x: ge_append_outline_clipped.x + ge_append_outline_clipped.width - ge_append_outline_b, y: ge_append_outline_clipped.y + ge_append_outline_b, width: ge_append_outline_b, height: ge_append_outline_mid_h, color: ge_append_outline_color})
    end
    give ge_append_outline_out
  end

  to build_overlay_frame(ge_build_overlay_frame_target, ge_build_overlay_frame_root, ge_build_overlay_frame_event, ge_build_overlay_frame_layout)
    let ge_build_overlay_frame_lay = sanitize_overlay_layout(ge_build_overlay_frame_layout)
    let ge_build_overlay_frame_commands = []
    let ge_build_overlay_frame_frame_w = ge_build_overlay_frame_lay.width
    let ge_build_overlay_frame_frame_h = ge_build_overlay_frame_lay.height
    if ge_build_overlay_frame_frame_w <= 0 or ge_build_overlay_frame_frame_h <= 0 then
      let ge_build_overlay_frame_zero_result = dispatch_empty_result(ge_build_overlay_frame_event)
      give {target: ge_build_overlay_frame_target, x: ge_build_overlay_frame_lay.x, y: ge_build_overlay_frame_lay.y, width: ge_build_overlay_frame_frame_w, height: ge_build_overlay_frame_frame_h, hit_found: no, target_id: "", path_ids: [], delivered_count: 0, event: ge_build_overlay_frame_zero_result.event, dispatch: ge_build_overlay_frame_zero_result, commands: ge_build_overlay_frame_commands}
    end
    let ge_build_overlay_frame_snap = {target: ge_build_overlay_frame_target, root: ge_build_overlay_frame_root, event: ge_build_overlay_frame_event, layout: ge_build_overlay_frame_layout, lay: ge_build_overlay_frame_lay, commands: ge_build_overlay_frame_commands, frame_w: ge_build_overlay_frame_frame_w, frame_h: ge_build_overlay_frame_frame_h}
    set build_overlay_snapshot_stack to push(build_overlay_snapshot_stack, ge_build_overlay_frame_snap)
    let ge_build_overlay_frame_result = nothing
    let ge_build_overlay_frame_dispatch_ok = yes
    try
      set ge_build_overlay_frame_result to dispatch(ge_build_overlay_frame_root, ge_build_overlay_frame_event)
      set ge_build_overlay_frame_dispatch_ok to yes
    catch ge_build_overlay_frame_dispatch_err
      set ge_build_overlay_frame_dispatch_ok to no
    end
    let ge_build_overlay_frame_snap_len = length of build_overlay_snapshot_stack
    let ge_build_overlay_frame_restore = build_overlay_snapshot_stack[ge_build_overlay_frame_snap_len - 1]
    set build_overlay_snapshot_stack to take(build_overlay_snapshot_stack, ge_build_overlay_frame_snap_len - 1)
    set ge_build_overlay_frame_target to ge_build_overlay_frame_restore.target
    set ge_build_overlay_frame_root to ge_build_overlay_frame_restore.root
    set ge_build_overlay_frame_event to ge_build_overlay_frame_restore.event
    set ge_build_overlay_frame_layout to ge_build_overlay_frame_restore.layout
    set ge_build_overlay_frame_lay to ge_build_overlay_frame_restore.lay
    set ge_build_overlay_frame_commands to ge_build_overlay_frame_restore.commands
    set ge_build_overlay_frame_frame_w to ge_build_overlay_frame_restore.frame_w
    set ge_build_overlay_frame_frame_h to ge_build_overlay_frame_restore.frame_h
    if ge_build_overlay_frame_dispatch_ok == no then
      set ge_build_overlay_frame_result to dispatch_empty_result(ge_build_overlay_frame_event)
    end
    let ge_build_overlay_frame_clean_tid = ""
    if is_text(ge_build_overlay_frame_result.target_id) then
      set ge_build_overlay_frame_clean_tid to sanitize_text_value(ge_build_overlay_frame_result.target_id, max_text_length())
    end
    let ge_build_overlay_frame_frame_rect = {x: ge_build_overlay_frame_lay.x, y: ge_build_overlay_frame_lay.y, width: ge_build_overlay_frame_frame_w, height: ge_build_overlay_frame_frame_h}
    if ge_build_overlay_frame_lay.show_background == yes then
      set ge_build_overlay_frame_commands to push(ge_build_overlay_frame_commands, {op: "fill_rect", x: ge_build_overlay_frame_lay.x, y: ge_build_overlay_frame_lay.y, width: ge_build_overlay_frame_frame_w, height: ge_build_overlay_frame_frame_h, color: ge_build_overlay_frame_lay.bg})
    end
    let ge_build_overlay_frame_path = ge_build_overlay_frame_result.path
    if is_list(ge_build_overlay_frame_path) then
      let ge_build_overlay_frame_tindex = (length of ge_build_overlay_frame_path) - 1
      let ge_build_overlay_frame_i = 0
      while ge_build_overlay_frame_i < length of ge_build_overlay_frame_path
        let ge_build_overlay_frame_color = ge_build_overlay_frame_lay.bubble_color
        if ge_build_overlay_frame_i < ge_build_overlay_frame_tindex then
          set ge_build_overlay_frame_color to ge_build_overlay_frame_lay.capture_color
        end
        if ge_build_overlay_frame_i == ge_build_overlay_frame_tindex then
          set ge_build_overlay_frame_color to ge_build_overlay_frame_lay.hit_color
        end
        let ge_build_overlay_frame_r = node_rect(ge_build_overlay_frame_path[ge_build_overlay_frame_i])
        set ge_build_overlay_frame_commands to append_outline(ge_build_overlay_frame_commands, ge_build_overlay_frame_r, ge_build_overlay_frame_color, ge_build_overlay_frame_lay.border, ge_build_overlay_frame_lay.x, ge_build_overlay_frame_lay.y, ge_build_overlay_frame_frame_rect)
        set ge_build_overlay_frame_i to ge_build_overlay_frame_i + 1
      end
    end
    let ge_build_overlay_frame_ev = ge_build_overlay_frame_result.event
    if is_pointer_type(ge_build_overlay_frame_ev.type) and ge_build_overlay_frame_ev.valid_point == yes then
      let ge_build_overlay_frame_px = ge_build_overlay_frame_lay.x + ge_build_overlay_frame_ev.x
      let ge_build_overlay_frame_py = ge_build_overlay_frame_lay.y + ge_build_overlay_frame_ev.y
      let ge_build_overlay_frame_ms = ge_build_overlay_frame_lay.marker_size
      if ge_build_overlay_frame_ms > 0 then
        let ge_build_overlay_frame_half = floor(ge_build_overlay_frame_ms / 2)
        let ge_build_overlay_frame_mx = ge_build_overlay_frame_px - ge_build_overlay_frame_half
        let ge_build_overlay_frame_my = ge_build_overlay_frame_py - ge_build_overlay_frame_half
        let ge_build_overlay_frame_marker_rect = intersect_raw_rect(ge_build_overlay_frame_mx, ge_build_overlay_frame_my, ge_build_overlay_frame_ms, ge_build_overlay_frame_ms, ge_build_overlay_frame_frame_rect)
        if ge_build_overlay_frame_marker_rect.width > 0 and ge_build_overlay_frame_marker_rect.height > 0 then
          set ge_build_overlay_frame_commands to push(ge_build_overlay_frame_commands, {op: "fill_rect", x: ge_build_overlay_frame_marker_rect.x, y: ge_build_overlay_frame_marker_rect.y, width: ge_build_overlay_frame_marker_rect.width, height: ge_build_overlay_frame_marker_rect.height, color: ge_build_overlay_frame_lay.hit_color})
        end
      end
    end
    let ge_build_overlay_frame_label_ev = ge_build_overlay_frame_result.event
    if is_text(ge_build_overlay_frame_clean_tid) then
      if text.grapheme_count(ge_build_overlay_frame_clean_tid) > 0 then
        set ge_build_overlay_frame_label_ev to event_with_target(ge_build_overlay_frame_result.event, ge_build_overlay_frame_clean_tid)
      end
    end
    let ge_build_overlay_frame_label = sanitize_line_text(tui_event_line(ge_build_overlay_frame_label_ev))
    let ge_build_overlay_frame_text_w = ge_build_overlay_frame_frame_w - ge_build_overlay_frame_lay.padding * 2
    if ge_build_overlay_frame_text_w > 0 and text.grapheme_count(ge_build_overlay_frame_label) > 0 then
      set ge_build_overlay_frame_commands to push(ge_build_overlay_frame_commands, {op: "draw_text", x: ge_build_overlay_frame_lay.x + ge_build_overlay_frame_lay.padding, y: ge_build_overlay_frame_lay.y + ge_build_overlay_frame_lay.padding, width: ge_build_overlay_frame_text_w, height: 1, text: ge_build_overlay_frame_label, color: ge_build_overlay_frame_lay.text_color})
    end
    give {target: ge_build_overlay_frame_target, x: ge_build_overlay_frame_lay.x, y: ge_build_overlay_frame_lay.y, width: ge_build_overlay_frame_frame_w, height: ge_build_overlay_frame_frame_h, hit_found: ge_build_overlay_frame_result.hit.found, target_id: ge_build_overlay_frame_clean_tid, path_ids: ge_build_overlay_frame_result.path_ids, delivered_count: ge_build_overlay_frame_result.delivered_count, event: ge_build_overlay_frame_result.event, dispatch: ge_build_overlay_frame_result, commands: ge_build_overlay_frame_commands}
  end

  to render_rbos_fb(ge_render_rbos_fb_root, ge_render_rbos_fb_event, ge_render_rbos_fb_layout)
    give build_overlay_frame("rbos-fb", ge_render_rbos_fb_root, ge_render_rbos_fb_event, ge_render_rbos_fb_layout)
  end

  to fb_frame(ge_fb_frame_root, ge_fb_frame_event, ge_fb_frame_layout)
    give render_rbos_fb(ge_fb_frame_root, ge_fb_frame_event, ge_fb_frame_layout)
  end

  to render_wasm(ge_render_wasm_root, ge_render_wasm_event, ge_render_wasm_layout)
    give build_overlay_frame("wasm", ge_render_wasm_root, ge_render_wasm_event, ge_render_wasm_layout)
  end

  to wasm_frame(ge_wasm_frame_root, ge_wasm_frame_event, ge_wasm_frame_layout)
    give render_wasm(ge_wasm_frame_root, ge_wasm_frame_event, ge_wasm_frame_layout)
  end

  to wasm_commands(ge_wasm_commands_result)
    let ge_wasm_commands_out = []
    if not (is_record(ge_wasm_commands_result)) then
      give ge_wasm_commands_out
    end
    if not (is_record(ge_wasm_commands_result.event)) then
      give ge_wasm_commands_out
    end
    let ge_wasm_commands_ev = normalize_event(ge_wasm_commands_result.event)
    let ge_wasm_commands_tgt = ""
    if is_text(ge_wasm_commands_result.target_id) then
      set ge_wasm_commands_tgt to sanitize_text_value(ge_wasm_commands_result.target_id, max_text_length())
    end
    set ge_wasm_commands_out to push(ge_wasm_commands_out, {op: "event", type: ge_wasm_commands_ev.type, x: ge_wasm_commands_ev.x, y: ge_wasm_commands_ev.y, valid_point: ge_wasm_commands_ev.valid_point, key: ge_wasm_commands_ev.key, target: ge_wasm_commands_tgt, timestamp: ge_wasm_commands_ev.timestamp})
    let ge_wasm_commands_delivered = ge_wasm_commands_result.delivered
    let ge_wasm_commands_valid_count = 0
    let ge_wasm_commands_raw_len = 0
    let ge_wasm_commands_delivered_malformed = no
    if is_list(ge_wasm_commands_delivered) then
      set ge_wasm_commands_raw_len to length of ge_wasm_commands_delivered
      let ge_wasm_commands_scan_limit = ge_wasm_commands_raw_len
      if ge_wasm_commands_scan_limit > max_deliveries_per_dispatch() then
        set ge_wasm_commands_scan_limit to max_deliveries_per_dispatch()
      end
      let ge_wasm_commands_i = 0
      while ge_wasm_commands_i < ge_wasm_commands_scan_limit
        let ge_wasm_commands_d = ge_wasm_commands_delivered[ge_wasm_commands_i]
        if valid_delivered_item(ge_wasm_commands_d) then
          set ge_wasm_commands_valid_count to ge_wasm_commands_valid_count + 1
          if length of ge_wasm_commands_out < max_wasm_commands_per_dispatch() then
            let ge_wasm_commands_dorder = sanitize_whole(ge_wasm_commands_d.order, 0, 0, 1000000000)
            set ge_wasm_commands_out to push(ge_wasm_commands_out, {op: "deliver", phase: ge_wasm_commands_d.phase, node_id: sanitize_text_value(ge_wasm_commands_d.node_id, max_text_length()), handler_id: sanitize_text_value(ge_wasm_commands_d.handler_id, max_text_length()), order: ge_wasm_commands_dorder})
          end
        end
        set ge_wasm_commands_i to ge_wasm_commands_i + 1
      end
    else
      if not (ge_wasm_commands_delivered is nothing) then
        set ge_wasm_commands_delivered_malformed to yes
      end
    end
    let ge_wasm_commands_dcount = ge_wasm_commands_valid_count
    let ge_wasm_commands_claimed = sanitize_whole(ge_wasm_commands_result.delivered_count, 0, 0, max_deliveries_per_dispatch())
    let ge_wasm_commands_untrusted = no
    if ge_wasm_commands_claimed != ge_wasm_commands_valid_count then
      set ge_wasm_commands_untrusted to yes
    end
    if ge_wasm_commands_raw_len > max_deliveries_per_dispatch() or ge_wasm_commands_raw_len != ge_wasm_commands_valid_count then
      set ge_wasm_commands_untrusted to yes
    end
    let ge_wasm_commands_claimed_raw = ge_wasm_commands_result.delivered_count
    if not (is_number(ge_wasm_commands_claimed_raw)) then
      set ge_wasm_commands_untrusted to yes
    else
      if not (is_finite_number(ge_wasm_commands_claimed_raw)) or ge_wasm_commands_claimed_raw > max_deliveries_per_dispatch() or ge_wasm_commands_claimed_raw < 0 or ge_wasm_commands_claimed_raw != floor(ge_wasm_commands_claimed_raw) then
        set ge_wasm_commands_untrusted to yes
      end
    end
    if ge_wasm_commands_delivered_malformed == yes then
      set ge_wasm_commands_untrusted to yes
    end
    let ge_wasm_commands_stopped = no
    if ge_wasm_commands_result.stopped == yes then
      set ge_wasm_commands_stopped to yes
    end
    let ge_wasm_commands_pd = no
    if ge_wasm_commands_result.default_prevented == yes then
      set ge_wasm_commands_pd to yes
    end
    let ge_wasm_commands_handled = no
    if ge_wasm_commands_result.handled == yes then
      set ge_wasm_commands_handled to yes
    end
    if length of ge_wasm_commands_out < max_wasm_commands_per_dispatch() then
      let ge_wasm_commands_result_cmd = {op: "result", stopped: ge_wasm_commands_stopped, default_prevented: ge_wasm_commands_pd, handled: ge_wasm_commands_handled, delivered_count: ge_wasm_commands_dcount}
      if ge_wasm_commands_untrusted == yes then
        set ge_wasm_commands_result_cmd to {op: "result", stopped: ge_wasm_commands_stopped, default_prevented: ge_wasm_commands_pd, handled: ge_wasm_commands_handled, delivered_count: ge_wasm_commands_dcount, untrusted: yes, truncated: yes}
      end
      set ge_wasm_commands_out to push(ge_wasm_commands_out, ge_wasm_commands_result_cmd)
    end
    give ge_wasm_commands_out
  end

  to wasm_event_stream(ge_wasm_event_stream_root, ge_wasm_event_stream_events)
    let ge_wasm_event_stream_out = {target: "wasm", count: 0, commands: [], truncated: no}
    if not (is_list(ge_wasm_event_stream_events)) then
      give ge_wasm_event_stream_out
    end
    let ge_wasm_event_stream_input_count = length of ge_wasm_event_stream_events
    let ge_wasm_event_stream_limit = ge_wasm_event_stream_input_count
    let ge_wasm_event_stream_input_over = no
    if ge_wasm_event_stream_limit > max_batch_events() then
      set ge_wasm_event_stream_limit to max_batch_events()
      set ge_wasm_event_stream_input_over to yes
    end
    let ge_wasm_event_stream_commands = []
    let ge_wasm_event_stream_emitted = 0
    let ge_wasm_event_stream_i = 0
    let ge_wasm_event_stream_budget = max_batch_deliveries()
    let ge_wasm_event_stream_work = 0
    let ge_wasm_event_stream_truncated = no
    let ge_wasm_event_stream_reason = ""
    while ge_wasm_event_stream_i < ge_wasm_event_stream_limit and ge_wasm_event_stream_truncated == no
      if ge_wasm_event_stream_budget <= 0 or ge_wasm_event_stream_work >= max_batch_work() then
        set ge_wasm_event_stream_truncated to yes
        set ge_wasm_event_stream_reason to "batch_budget"
      else
        let ge_wasm_event_stream_remaining_work = max_batch_work() - ge_wasm_event_stream_work
        let ge_wasm_event_stream_scan_weight = 8
        let ge_wasm_event_stream_scan_budget = floor(ge_wasm_event_stream_remaining_work / ge_wasm_event_stream_scan_weight)
        let ge_wasm_event_stream_est = estimate_dispatch_deliveries(ge_wasm_event_stream_root, ge_wasm_event_stream_events[ge_wasm_event_stream_i], ge_wasm_event_stream_budget, ge_wasm_event_stream_scan_budget)
        set ge_wasm_event_stream_work to ge_wasm_event_stream_work + ge_wasm_event_stream_est.scans * ge_wasm_event_stream_scan_weight + ge_wasm_event_stream_est.traversal
        if ge_wasm_event_stream_est.exhausted == yes or ge_wasm_event_stream_work >= max_batch_work() then
          set ge_wasm_event_stream_truncated to yes
          set ge_wasm_event_stream_reason to "batch_budget"
        else
          let ge_wasm_event_stream_estimate = ge_wasm_event_stream_est.estimate
          let ge_wasm_event_stream_remaining_cmd = max_wasm_stream_commands() - length of ge_wasm_event_stream_commands
          if ge_wasm_event_stream_remaining_cmd < 4 + ge_wasm_event_stream_estimate then
            set ge_wasm_event_stream_truncated to yes
            set ge_wasm_event_stream_reason to "command_budget"
          else
            let ge_wasm_event_stream_cmd_cap = ge_wasm_event_stream_remaining_cmd - 4
            let ge_wasm_event_stream_dispatch_budget = ge_wasm_event_stream_budget
            let ge_wasm_event_stream_cmd_clamped = no
            if ge_wasm_event_stream_dispatch_budget > ge_wasm_event_stream_cmd_cap then
              set ge_wasm_event_stream_dispatch_budget to ge_wasm_event_stream_cmd_cap
              set ge_wasm_event_stream_cmd_clamped to yes
            end
            let ge_wasm_event_stream_frame = {root: ge_wasm_event_stream_root, events: ge_wasm_event_stream_events, out: ge_wasm_event_stream_out, input_count: ge_wasm_event_stream_input_count, limit: ge_wasm_event_stream_limit, input_over: ge_wasm_event_stream_input_over, commands: ge_wasm_event_stream_commands, emitted: ge_wasm_event_stream_emitted, i: ge_wasm_event_stream_i, budget: ge_wasm_event_stream_budget, work: ge_wasm_event_stream_work, truncated: ge_wasm_event_stream_truncated, reason: ge_wasm_event_stream_reason, dispatch_budget: ge_wasm_event_stream_dispatch_budget, cmd_clamped: ge_wasm_event_stream_cmd_clamped}
            set wasm_event_stream_frames to push(wasm_event_stream_frames, ge_wasm_event_stream_frame)
            let ge_wasm_event_stream_result = nothing
            let ge_wasm_event_stream_call_ok = yes
            try
              set ge_wasm_event_stream_result to dispatch_with_budget(ge_wasm_event_stream_root, ge_wasm_event_stream_events[ge_wasm_event_stream_i], ge_wasm_event_stream_dispatch_budget)
              set ge_wasm_event_stream_call_ok to yes
            catch ge_wasm_event_stream_err
              set ge_wasm_event_stream_call_ok to no
            end
            let ge_wasm_event_stream_frame_len = length of wasm_event_stream_frames
            let ge_wasm_event_stream_restore = wasm_event_stream_frames[ge_wasm_event_stream_frame_len - 1]
            set wasm_event_stream_frames to take(wasm_event_stream_frames, ge_wasm_event_stream_frame_len - 1)
            set ge_wasm_event_stream_root to ge_wasm_event_stream_restore.root
            set ge_wasm_event_stream_events to ge_wasm_event_stream_restore.events
            set ge_wasm_event_stream_out to ge_wasm_event_stream_restore.out
            set ge_wasm_event_stream_input_count to ge_wasm_event_stream_restore.input_count
            set ge_wasm_event_stream_limit to ge_wasm_event_stream_restore.limit
            set ge_wasm_event_stream_input_over to ge_wasm_event_stream_restore.input_over
            set ge_wasm_event_stream_commands to ge_wasm_event_stream_restore.commands
            set ge_wasm_event_stream_emitted to ge_wasm_event_stream_restore.emitted
            set ge_wasm_event_stream_i to ge_wasm_event_stream_restore.i
            set ge_wasm_event_stream_budget to ge_wasm_event_stream_restore.budget
            set ge_wasm_event_stream_work to ge_wasm_event_stream_restore.work
            set ge_wasm_event_stream_truncated to ge_wasm_event_stream_restore.truncated
            set ge_wasm_event_stream_reason to ge_wasm_event_stream_restore.reason
            set ge_wasm_event_stream_dispatch_budget to ge_wasm_event_stream_restore.dispatch_budget
            set ge_wasm_event_stream_cmd_clamped to ge_wasm_event_stream_restore.cmd_clamped
            if ge_wasm_event_stream_call_ok == no then
              give 1 / 0
            end
            let ge_wasm_event_stream_cmds = wasm_commands(ge_wasm_event_stream_result)
            set ge_wasm_event_stream_commands to push(ge_wasm_event_stream_commands, {op: "dispatch", index: ge_wasm_event_stream_i})
            let ge_wasm_event_stream_j = 0
            while ge_wasm_event_stream_j < length of ge_wasm_event_stream_cmds
              set ge_wasm_event_stream_commands to push(ge_wasm_event_stream_commands, ge_wasm_event_stream_cmds[ge_wasm_event_stream_j])
              set ge_wasm_event_stream_j to ge_wasm_event_stream_j + 1
            end
            set ge_wasm_event_stream_emitted to ge_wasm_event_stream_emitted + 1
            let ge_wasm_event_stream_used = ge_wasm_event_stream_result.delivered_count
            if ge_wasm_event_stream_used > ge_wasm_event_stream_budget then
              set ge_wasm_event_stream_used to ge_wasm_event_stream_budget
            end
            set ge_wasm_event_stream_budget to ge_wasm_event_stream_budget - ge_wasm_event_stream_used
            let ge_wasm_event_stream_spent = runtime_guard.last_work
            if ge_wasm_event_stream_spent < 1 + ge_wasm_event_stream_used then
              set ge_wasm_event_stream_spent to 1 + ge_wasm_event_stream_used
            end
            set ge_wasm_event_stream_work to ge_wasm_event_stream_work + ge_wasm_event_stream_spent
            set ge_wasm_event_stream_i to ge_wasm_event_stream_i + 1
            if ge_wasm_event_stream_cmd_clamped == yes and ge_wasm_event_stream_result.delivered_count >= ge_wasm_event_stream_dispatch_budget then
              set ge_wasm_event_stream_truncated to yes
              set ge_wasm_event_stream_reason to "command_budget"
            end
          end
        end
      end
    end
    if ge_wasm_event_stream_input_over == yes and ge_wasm_event_stream_truncated == no then
      set ge_wasm_event_stream_truncated to yes
      set ge_wasm_event_stream_reason to "batch_events"
    end
    if ge_wasm_event_stream_truncated == yes and length of ge_wasm_event_stream_commands < max_wasm_stream_commands() then
      set ge_wasm_event_stream_commands to push(ge_wasm_event_stream_commands, {op: "truncated", reason: ge_wasm_event_stream_reason, emitted: ge_wasm_event_stream_emitted})
    end
    give {target: "wasm", count: ge_wasm_event_stream_emitted, commands: ge_wasm_event_stream_commands, truncated: ge_wasm_event_stream_truncated}
  end
end
