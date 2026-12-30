import text

module gui_scroll_list

  // ---------------------------------------------------------------------------
  // Bounds and normalization helpers
  // ---------------------------------------------------------------------------

  to max_total_value()
    give 1000000000
  end

  to max_height_value()
    give 1000
  end

  to max_overscan_value()
    give 100
  end

  to max_row_height_value()
    give 100000
  end

  to max_text_width_value()
    give 4096
  end

  to max_coord_value()
    give 1000000
  end

  to max_frame_width_value()
    give 4096
  end

  to max_frame_height_value()
    give 16384
  end

  to max_frame_pixels_value()
    give 16777216
  end

  to max_sanitize_chars_value()
    give 16384
  end

  to max_sanitize_scan_chars_value()
    give 524288
  end

  to max_sanitize_stream_chars_value()
    // Streamed chunks share the overall bounded scan budget so stripped
    // prefixes cannot hide trailing visible text at a small fixed cutoff.
    give max_sanitize_scan_chars_value()
  end

  to forbidden_prefix_class_text()
    // Character-class body for codepoints that sanitize_line drops outright,
    // excluding whitespace controls (normalized to spaces) and escape
    // introducers (which consume following sequence bytes). Braces are
    // injected via escapes so Redblue does not treat them as interpolation.
    let gsl_fpc_ob = "\u007B"
    let gsl_fpc_cb = "\u007D"
    let gsl_fpc_raw = "\\u(0)-\\u(8)\\u(B)-\\u(C)\\u(E)-\\u(1A)\\u(1C)-\\u(1F)\\u(7F)-\\u(84)\\u(86)-\\u(8F)\\u(91)-\\u(97)\\u(99)-\\u(9A)\\u(9C)\\u(AD)\\u(34F)\\u(600)-\\u(605)\\u(61C)\\u(6DD)\\u(70F)\\u(890)-\\u(891)\\u(8E2)\\u(180E)\\u(200B)-\\u(200C)\\u(200E)-\\u(200F)\\u(202A)-\\u(202E)\\u(2060)-\\u(206F)\\u(FEFF)\\u(FFF9)-\\u(FFFB)\\u(FFFD)\\u(110BD)\\u(110CD)\\u(13430)-\\u(1343F)\\u(1BCA0)-\\u(1BCA3)\\u(1D173)-\\u(1D17A)\\u(E0000)-\\u(E007F)\\u(E0100)-\\u(E01EF)"
    give text.replace(text.replace(gsl_fpc_raw, "(", gsl_fpc_ob), ")", gsl_fpc_cb)
  end

  to max_label_chars_value()
    give max_text_width_value() * max_grapheme_cluster_codepoints_value()
  end

  to max_frame_text_chars_value()
    give 262144
  end

  to max_row_sanitize_chars_value()
    // Bound work per rendered label before the streaming sanitizer: enough to
    // cover a full label budget plus one bounded strip chunk.
    give max_label_chars_value() + max_sanitize_chars_value()
  end

  to max_container_items_value()
    give 32
  end

  to max_container_chars_value()
    give 512
  end

  to max_marker_cells_value()
    give 8
  end

  to max_marker_chars_value()
    give 8
  end

  to max_grapheme_cluster_codepoints_value()
    give 64
  end

  to max_combining_marks_value()
    give 32
  end

  to max_zwj_emoji_components_value()
    give 8
  end

  public to clamp_whole_checked(value, fallback, least, most, nonfinite)
    if not (is_number(value)) then
      give fallback
    end
    if nonfinite or value != value then
      give fallback
    end
    if value < least then
      give least
    end
    if value > most then
      give most
    end
    give floor(value)
  end

  to clamp_whole(value, fallback, least, most)
    give clamp_whole_checked(value, fallback, least, most, no)
  end

  public to pack_state(total, height, scroll_top, selected, overscan, row_height)
    give {total: total, height: height, scroll_top: scroll_top, selected: selected, overscan: overscan, row_height: row_height}
  end

  public to clamp_state(state)
    if not (is_record(state)) then
      give pack_state(0, 0, 0, nothing, 0, 1)
    end
    let gsl_9_total = clamp_whole(state.total, 0, 0, max_total_value())
    let gsl_9_height = clamp_whole(state.height, 0, 0, max_height_value())
    let gsl_9_overscan = clamp_whole(state.overscan, 0, 0, max_overscan_value())
    let gsl_9_row_height = clamp_whole(state.row_height, 1, 1, max_row_height_value())
    let gsl_9_max_top = gsl_9_total - gsl_9_height
    if gsl_9_max_top < 0 then
      set gsl_9_max_top to 0
    end
    let gsl_9_top = clamp_whole(state.scroll_top, 0, 0, gsl_9_max_top)
    let gsl_9_selected = nothing
    if gsl_9_total > 0 then
      let gsl_9_raw_selected = state.selected
      if is_number(gsl_9_raw_selected) then
        if gsl_9_raw_selected == gsl_9_raw_selected then
          set gsl_9_selected to clamp_whole(gsl_9_raw_selected, 0, 0, gsl_9_total - 1)
        end
      end
    end
    give pack_state(gsl_9_total, gsl_9_height, gsl_9_top, gsl_9_selected, gsl_9_overscan, gsl_9_row_height)
  end

  public to new_viewport(total, height)
    give clamp_state(pack_state(total, height, 0, nothing, 0, 1))
  end

  public to max_scroll(state)
    let gsl_11_s = clamp_state(state)
    let gsl_11_result = gsl_11_s.total - gsl_11_s.height
    if gsl_11_result < 0 then
      give 0
    end
    give gsl_11_result
  end

  // ---------------------------------------------------------------------------
  // Scrolling state transitions (immutable)
  // ---------------------------------------------------------------------------

  public to scroll_to(state, top)
    let gsl_12_s = clamp_state(state)
    let gsl_12_limit = gsl_12_s.total - gsl_12_s.height
    if gsl_12_limit < 0 then
      set gsl_12_limit to 0
    end
    let gsl_12_new_top = clamp_whole(top, gsl_12_s.scroll_top, 0, gsl_12_limit)
    give pack_state(gsl_12_s.total, gsl_12_s.height, gsl_12_new_top, gsl_12_s.selected, gsl_12_s.overscan, gsl_12_s.row_height)
  end

  public to scroll_to_item(state, index)
    give scroll_to(state, index)
  end

  public to clamp_step_checked(gsl_83_value, gsl_83_fallback, gsl_83_least, gsl_83_most, gsl_83_nonfinite)
    if not (is_number(gsl_83_value)) then
      give gsl_83_fallback
    end
    if gsl_83_nonfinite or gsl_83_value != gsl_83_value then
      give gsl_83_fallback
    end
    if gsl_83_value < gsl_83_least then
      give gsl_83_least
    end
    if gsl_83_value > gsl_83_most then
      give gsl_83_most
    end
    let gsl_83_whole = floor(gsl_83_value)
    if gsl_83_value < 0 and gsl_83_whole != gsl_83_value then
      set gsl_83_whole to gsl_83_whole + 1
    end
    give gsl_83_whole
  end

  to clamp_step(gsl_83_value, gsl_83_fallback, gsl_83_least, gsl_83_most)
    give clamp_step_checked(gsl_83_value, gsl_83_fallback, gsl_83_least, gsl_83_most, no)
  end

  public to scroll_by(state, delta)
    let gsl_14_s = clamp_state(state)
    let gsl_14_bound = max_total_value()
    let gsl_14_step = clamp_step(delta, 0, 0 - gsl_14_bound, gsl_14_bound)
    let gsl_14_limit = gsl_14_s.total - gsl_14_s.height
    if gsl_14_limit < 0 then
      set gsl_14_limit to 0
    end
    let gsl_14_target = gsl_14_s.scroll_top + gsl_14_step
    if gsl_14_target < 0 then
      set gsl_14_target to 0
    end
    if gsl_14_target > gsl_14_limit then
      set gsl_14_target to gsl_14_limit
    end
    give pack_state(gsl_14_s.total, gsl_14_s.height, gsl_14_target, gsl_14_s.selected, gsl_14_s.overscan, gsl_14_s.row_height)
  end

  public to page_down(state)
    let gsl_15_s = clamp_state(state)
    give scroll_by(gsl_15_s, gsl_15_s.height)
  end

  public to page_up(state)
    let gsl_16_s = clamp_state(state)
    give scroll_by(gsl_16_s, 0 - gsl_16_s.height)
  end

  public to scroll_home(state)
    give scroll_to(state, 0)
  end

  public to scroll_to_end(state)
    let gsl_18_s = clamp_state(state)
    let gsl_18_limit = gsl_18_s.total - gsl_18_s.height
    if gsl_18_limit < 0 then
      set gsl_18_limit to 0
    end
    give scroll_to(gsl_18_s, gsl_18_limit)
  end

  public to with_total(state, total)
    let gsl_19_s = clamp_state(state)
    let gsl_19_next_total = clamp_whole(total, gsl_19_s.total, 0, max_total_value())
    give clamp_state(pack_state(gsl_19_next_total, gsl_19_s.height, gsl_19_s.scroll_top, gsl_19_s.selected, gsl_19_s.overscan, gsl_19_s.row_height))
  end

  public to with_height(state, height)
    let gsl_20_s = clamp_state(state)
    let gsl_20_next_height = clamp_whole(height, gsl_20_s.height, 0, max_height_value())
    give clamp_state(pack_state(gsl_20_s.total, gsl_20_next_height, gsl_20_s.scroll_top, gsl_20_s.selected, gsl_20_s.overscan, gsl_20_s.row_height))
  end

  public to resize(state, height)
    give with_height(state, height)
  end

  public to with_overscan(state, overscan)
    let gsl_22_s = clamp_state(state)
    let gsl_22_next_overscan = clamp_whole(overscan, gsl_22_s.overscan, 0, max_overscan_value())
    give clamp_state(pack_state(gsl_22_s.total, gsl_22_s.height, gsl_22_s.scroll_top, gsl_22_s.selected, gsl_22_next_overscan, gsl_22_s.row_height))
  end

  public to with_row_height(state, row_height)
    let gsl_23_s = clamp_state(state)
    let gsl_23_next_row_height = clamp_whole(row_height, gsl_23_s.row_height, 1, max_row_height_value())
    give clamp_state(pack_state(gsl_23_s.total, gsl_23_s.height, gsl_23_s.scroll_top, gsl_23_s.selected, gsl_23_s.overscan, gsl_23_next_row_height))
  end

  // ---------------------------------------------------------------------------
  // O(1) viewport windows
  // ---------------------------------------------------------------------------

  public to visible_range(state)
    let gsl_24_s = clamp_state(state)
    if gsl_24_s.total == 0 or gsl_24_s.height == 0 then
      give {start: 0, stop: 0, count: 0, first: nothing, last: nothing}
    end
    let gsl_24_start = gsl_24_s.scroll_top
    let gsl_24_stop = gsl_24_start + gsl_24_s.height
    if gsl_24_stop > gsl_24_s.total then
      set gsl_24_stop to gsl_24_s.total
    end
    let gsl_24_count = gsl_24_stop - gsl_24_start
    if gsl_24_count < 0 then
      set gsl_24_count to 0
    end
    let gsl_24_first = nothing
    let gsl_24_last = nothing
    if gsl_24_count > 0 then
      set gsl_24_first to gsl_24_start
      set gsl_24_last to gsl_24_stop - 1
    end
    give {start: gsl_24_start, stop: gsl_24_stop, count: gsl_24_count, first: gsl_24_first, last: gsl_24_last}
  end

  public to render_range(state)
    let gsl_25_s = clamp_state(state)
    if gsl_25_s.total == 0 or gsl_25_s.height == 0 then
      give {start: 0, stop: 0, count: 0, first: nothing, last: nothing}
    end
    let gsl_25_window = visible_range(gsl_25_s)
    let gsl_25_start = gsl_25_window.start - gsl_25_s.overscan
    if gsl_25_start < 0 then
      set gsl_25_start to 0
    end
    let gsl_25_stop = gsl_25_window.stop + gsl_25_s.overscan
    if gsl_25_stop > gsl_25_s.total then
      set gsl_25_stop to gsl_25_s.total
    end
    let gsl_25_count = gsl_25_stop - gsl_25_start
    if gsl_25_count < 0 then
      set gsl_25_count to 0
    end
    let gsl_25_first = nothing
    let gsl_25_last = nothing
    if gsl_25_count > 0 then
      set gsl_25_first to gsl_25_start
      set gsl_25_last to gsl_25_stop - 1
    end
    give {start: gsl_25_start, stop: gsl_25_stop, count: gsl_25_count, first: gsl_25_first, last: gsl_25_last}
  end

  public to visible_indices(state)
    let gsl_26_window = visible_range(state)
    let gsl_26_out = []
    let gsl_26_i = gsl_26_window.start
    while gsl_26_i < gsl_26_window.stop
      set gsl_26_out to push(gsl_26_out, gsl_26_i)
      set gsl_26_i to gsl_26_i + 1
    end
    give gsl_26_out
  end

  public to render_indices(state)
    let gsl_27_window = render_range(state)
    let gsl_27_out = []
    let gsl_27_i = gsl_27_window.start
    while gsl_27_i < gsl_27_window.stop
      set gsl_27_out to push(gsl_27_out, gsl_27_i)
      set gsl_27_i to gsl_27_i + 1
    end
    give gsl_27_out
  end

  public to item_at(items, index)
    if not (is_list(items)) then
      give {found: no, value: nothing}
    end
    if not (is_number(index)) then
      give {found: no, value: nothing}
    end
    if index != index then
      give {found: no, value: nothing}
    end
    if index < 0 then
      give {found: no, value: nothing}
    end
    let gsl_28_count = length of items
    if index >= gsl_28_count then
      give {found: no, value: nothing}
    end
    let gsl_28_idx = floor(index)
    if gsl_28_idx < 0 or gsl_28_idx >= gsl_28_count then
      give {found: no, value: nothing}
    end
    give {found: yes, value: items[gsl_28_idx]}
  end

  public to item_or(items, index, fallback)
    let gsl_29_result = item_at(items, index)
    if gsl_29_result.found then
      give gsl_29_result.value
    end
    give fallback
  end

  public to visible_items(items, state)
    let gsl_30_out = []
    if not (is_list(items)) then
      give gsl_30_out
    end
    let gsl_30_window = visible_range(state)
    let gsl_30_count = length of items
    let gsl_30_i = gsl_30_window.start
    while gsl_30_i < gsl_30_window.stop
      if gsl_30_i >= 0 and gsl_30_i < gsl_30_count then
        set gsl_30_out to push(gsl_30_out, items[gsl_30_i])
      end
      set gsl_30_i to gsl_30_i + 1
    end
    give gsl_30_out
  end

  public to render_items(items, state)
    let gsl_31_out = []
    if not (is_list(items)) then
      give gsl_31_out
    end
    let gsl_31_window = render_range(state)
    let gsl_31_count = length of items
    let gsl_31_i = gsl_31_window.start
    while gsl_31_i < gsl_31_window.stop
      if gsl_31_i >= 0 and gsl_31_i < gsl_31_count then
        set gsl_31_out to push(gsl_31_out, items[gsl_31_i])
      end
      set gsl_31_i to gsl_31_i + 1
    end
    give gsl_31_out
  end

  // ---------------------------------------------------------------------------
  // Selection and reveal
  // ---------------------------------------------------------------------------

  public to select(state, index)
    let gsl_32_s = clamp_state(state)
    if gsl_32_s.total == 0 then
      give pack_state(gsl_32_s.total, gsl_32_s.height, gsl_32_s.scroll_top, nothing, gsl_32_s.overscan, gsl_32_s.row_height)
    end
    // Malformed indices are a no-op like scroll_to/reveal: preserve any
    // existing selection instead of silently clearing it.
    if not (is_number(index)) then
      give pack_state(gsl_32_s.total, gsl_32_s.height, gsl_32_s.scroll_top, gsl_32_s.selected, gsl_32_s.overscan, gsl_32_s.row_height)
    end
    if index != index then
      give pack_state(gsl_32_s.total, gsl_32_s.height, gsl_32_s.scroll_top, gsl_32_s.selected, gsl_32_s.overscan, gsl_32_s.row_height)
    end
    let gsl_32_idx = clamp_whole_checked(index, gsl_32_s.selected, 0, gsl_32_s.total - 1, no)
    give pack_state(gsl_32_s.total, gsl_32_s.height, gsl_32_s.scroll_top, gsl_32_idx, gsl_32_s.overscan, gsl_32_s.row_height)
  end

  public to reveal(state, index)
    let gsl_33_s = clamp_state(state)
    if gsl_33_s.total == 0 or gsl_33_s.height == 0 then
      give gsl_33_s
    end
    if not (is_number(index)) then
      give gsl_33_s
    end
    if index != index then
      give gsl_33_s
    end
    let gsl_33_idx = clamp_whole(index, 0, 0, gsl_33_s.total - 1)
    let gsl_33_top = gsl_33_s.scroll_top
    if gsl_33_idx < gsl_33_s.scroll_top then
      set gsl_33_top to gsl_33_idx
    else
      let gsl_33_bottom = gsl_33_s.scroll_top + gsl_33_s.height
      if gsl_33_idx >= gsl_33_bottom then
        set gsl_33_top to gsl_33_idx - gsl_33_s.height + 1
      end
    end
    give scroll_to(gsl_33_s, gsl_33_top)
  end

  public to select_and_reveal(state, index)
    let gsl_34_s = clamp_state(state)
    if not (is_number(index)) then
      give gsl_34_s
    end
    if index != index then
      give gsl_34_s
    end
    let gsl_34_next = select(gsl_34_s, index)
    if gsl_34_next.selected is nothing then
      give gsl_34_next
    end
    give reveal(gsl_34_next, gsl_34_next.selected)
  end

  public to select_next(state)
    let gsl_35_s = clamp_state(state)
    if gsl_35_s.total == 0 then
      give pack_state(gsl_35_s.total, gsl_35_s.height, gsl_35_s.scroll_top, nothing, gsl_35_s.overscan, gsl_35_s.row_height)
    end
    let gsl_35_idx = 0
    if is_number(gsl_35_s.selected) then
      set gsl_35_idx to gsl_35_s.selected + 1
      if gsl_35_idx > gsl_35_s.total - 1 then
        set gsl_35_idx to gsl_35_s.total - 1
      end
    end
    let gsl_35_next = select(gsl_35_s, gsl_35_idx)
    give reveal(gsl_35_next, gsl_35_next.selected)
  end

  public to select_prev(state)
    let gsl_36_s = clamp_state(state)
    if gsl_36_s.total == 0 then
      give pack_state(gsl_36_s.total, gsl_36_s.height, gsl_36_s.scroll_top, nothing, gsl_36_s.overscan, gsl_36_s.row_height)
    end
    let gsl_36_idx = 0
    if is_number(gsl_36_s.selected) then
      set gsl_36_idx to gsl_36_s.selected - 1
      if gsl_36_idx < 0 then
        set gsl_36_idx to 0
      end
    end
    let gsl_36_next = select(gsl_36_s, gsl_36_idx)
    give reveal(gsl_36_next, gsl_36_next.selected)
  end

  public to move_selection(state, delta)
    let gsl_37_s = clamp_state(state)
    if gsl_37_s.total == 0 then
      give pack_state(gsl_37_s.total, gsl_37_s.height, gsl_37_s.scroll_top, nothing, gsl_37_s.overscan, gsl_37_s.row_height)
    end
    let gsl_37_base = 0
    if is_number(gsl_37_s.selected) then
      set gsl_37_base to gsl_37_s.selected
    end
    let gsl_37_step = clamp_step(delta, 0, 0 - max_total_value(), max_total_value())
    let gsl_37_target = gsl_37_base + gsl_37_step
    if gsl_37_target < 0 then
      set gsl_37_target to 0
    end
    if gsl_37_target > gsl_37_s.total - 1 then
      set gsl_37_target to gsl_37_s.total - 1
    end
    let gsl_37_next = select(gsl_37_s, gsl_37_target)
    give reveal(gsl_37_next, gsl_37_next.selected)
  end

  // ---------------------------------------------------------------------------
  // Scrollbar and pixel hit testing
  // ---------------------------------------------------------------------------

  public to scrollbar(state)
    let gsl_38_s = clamp_state(state)
    let gsl_38_track = gsl_38_s.height
    if gsl_38_track <= 0 then
      give {needed: no, track: 0, thumb_start: 0, thumb_size: 0, ratio: 0}
    end
    if gsl_38_s.total <= gsl_38_s.height then
      give {needed: no, track: gsl_38_track, thumb_start: 0, thumb_size: gsl_38_track, ratio: 1}
    end
    let gsl_38_thumb = floor((gsl_38_track * gsl_38_track) / gsl_38_s.total)
    if gsl_38_thumb < 1 then
      set gsl_38_thumb to 1
    end
    if gsl_38_thumb > gsl_38_track then
      set gsl_38_thumb to gsl_38_track
    end
    let gsl_38_max_top = gsl_38_s.total - gsl_38_s.height
    if gsl_38_max_top < 1 then
      set gsl_38_max_top to 1
    end
    let gsl_38_travel = gsl_38_track - gsl_38_thumb
    let gsl_38_start = floor((gsl_38_travel * gsl_38_s.scroll_top) / gsl_38_max_top)
    if gsl_38_start < 0 then
      set gsl_38_start to 0
    end
    if gsl_38_start > gsl_38_travel then
      set gsl_38_start to gsl_38_travel
    end
    let gsl_38_ratio = gsl_38_s.height / gsl_38_s.total
    give {needed: yes, track: gsl_38_track, thumb_start: gsl_38_start, thumb_size: gsl_38_thumb, ratio: gsl_38_ratio}
  end


  // ---------------------------------------------------------------------------
  // UTF-8-safe text helpers (grapheme based, never byte slicing)
  // ---------------------------------------------------------------------------

  to is_scalar_text_value(gsl_41_v)
    if gsl_41_v is nothing then
      give yes
    end
    if is_text(gsl_41_v) then
      give yes
    end
    if is_number(gsl_41_v) then
      give yes
    end
    if type_of(gsl_41_v) == "yes/no" then
      give yes
    end
    give no
  end

  to scalar_text_size(gsl_42_v)
    if gsl_42_v is nothing then
      give 0
    end
    if is_text(gsl_42_v) then
      give length of gsl_42_v
    end
    if is_number(gsl_42_v) then
      give length of to_text(gsl_42_v)
    end
    if type_of(gsl_42_v) == "yes/no" then
      give 4
    end
    give 0
  end

  to scalar_items_within(gsl_44_items, gsl_44_budget)
    if gsl_44_budget < 0 then
      give no
    end
    if length of gsl_44_items > max_container_items_value() then
      give no
    end
    let gsl_44_total = 0
    let gsl_44_i = 0
    while gsl_44_i < length of gsl_44_items
      let gsl_44_v = gsl_44_items[gsl_44_i]
      if not (is_scalar_text_value(gsl_44_v)) then
        give no
      end
      set gsl_44_total to gsl_44_total + scalar_text_size(gsl_44_v)
      if gsl_44_total > gsl_44_budget then
        give no
      end
      set gsl_44_i to gsl_44_i + 1
    end
    give yes
  end

  to scalar_items_bounded(gsl_44_items)
    give scalar_items_within(gsl_44_items, max_container_chars_value())
  end

  to is_simple_container(gsl_45_v)
    if is_list(gsl_45_v) then
      give scalar_items_bounded(gsl_45_v)
    end
    // Records are quarantined from text coercion until Redblue exposes an
    // atomic field-count/size bound. keys(record) would materialize every key
    // before max_container_items_value() could be enforced (upstream tracking:
    // gui-018-record-field-count / [BLOCKED_BY_CORE]).
    give no
  end

  to coerce_text_limited(gsl_46_v, gsl_46_limit)
    let gsl_46_lim = clamp_whole(gsl_46_limit, 0, 0, max_label_chars_value())
    if gsl_46_lim <= 0 then
      give ""
    end
    if gsl_46_v is nothing then
      give ""
    end
    if is_text(gsl_46_v) then
      if length of gsl_46_v > gsl_46_lim then
        give text.slice(gsl_46_v, 0, gsl_46_lim)
      end
      give gsl_46_v
    end
    if is_number(gsl_46_v) then
      let gsl_46_num = to_text(gsl_46_v)
      if length of gsl_46_num > gsl_46_lim then
        give text.slice(gsl_46_num, 0, gsl_46_lim)
      end
      give gsl_46_num
    end
    if type_of(gsl_46_v) == "yes/no" then
      give to_text(gsl_46_v)
    end
    if is_simple_container(gsl_46_v) then
      let gsl_46_rep = to_text(gsl_46_v)
      if length of gsl_46_rep > gsl_46_lim then
        give text.slice(gsl_46_rep, 0, gsl_46_lim)
      end
      give gsl_46_rep
    end
    give ""
  end

  to utf8_char_step(gsl_70b_b, gsl_70b_n, gsl_70b_i)
    if gsl_70b_i < 0 or gsl_70b_i >= gsl_70b_n then
      give 0
    end
    let gsl_70b_b0 = gsl_70b_b[gsl_70b_i]
    if gsl_70b_b0 >= 0 and gsl_70b_b0 < 128 then
      give 1
    end
    if gsl_70b_b0 >= 194 and gsl_70b_b0 <= 223 then
      if gsl_70b_i + 1 >= gsl_70b_n then
        give 0
      end
      let gsl_70b_c1 = gsl_70b_b[gsl_70b_i + 1]
      if gsl_70b_c1 < 128 or gsl_70b_c1 > 191 then
        give 0
      end
      give 2
    end
    if gsl_70b_b0 >= 224 and gsl_70b_b0 <= 239 then
      if gsl_70b_i + 2 >= gsl_70b_n then
        give 0
      end
      let gsl_70b_c1 = gsl_70b_b[gsl_70b_i + 1]
      let gsl_70b_c2 = gsl_70b_b[gsl_70b_i + 2]
      if gsl_70b_c2 < 128 or gsl_70b_c2 > 191 then
        give 0
      end
      if gsl_70b_b0 == 224 then
        if gsl_70b_c1 < 160 or gsl_70b_c1 > 191 then
          give 0
        end
        give 3
      end
      if gsl_70b_b0 == 237 then
        if gsl_70b_c1 < 128 or gsl_70b_c1 > 159 then
          give 0
        end
        give 3
      end
      if gsl_70b_c1 < 128 or gsl_70b_c1 > 191 then
        give 0
      end
      give 3
    end
    if gsl_70b_b0 >= 240 and gsl_70b_b0 <= 244 then
      if gsl_70b_i + 3 >= gsl_70b_n then
        give 0
      end
      let gsl_70b_c1 = gsl_70b_b[gsl_70b_i + 1]
      let gsl_70b_c2 = gsl_70b_b[gsl_70b_i + 2]
      let gsl_70b_c3 = gsl_70b_b[gsl_70b_i + 3]
      if gsl_70b_c2 < 128 or gsl_70b_c2 > 191 or gsl_70b_c3 < 128 or gsl_70b_c3 > 191 then
        give 0
      end
      if gsl_70b_b0 == 240 then
        if gsl_70b_c1 < 144 or gsl_70b_c1 > 191 then
          give 0
        end
        give 4
      end
      if gsl_70b_b0 == 244 then
        if gsl_70b_c1 < 128 or gsl_70b_c1 > 143 then
          give 0
        end
        give 4
      end
      if gsl_70b_c1 < 128 or gsl_70b_c1 > 191 then
        give 0
      end
      give 4
    end
    give 0
  end

  to clean_utf8_bytes_limited(gsl_70c_b, gsl_70c_max)
    if not (is_list(gsl_70c_b)) then
      give ""
    end
    let gsl_70c_n = length of gsl_70c_b
    if gsl_70c_n > gsl_70c_max then
      give ""
    end
    let gsl_70c_i = 0
    while gsl_70c_i < gsl_70c_n
      let gsl_70c_byte = gsl_70c_b[gsl_70c_i]
      if not (is_number(gsl_70c_byte)) then
        give ""
      end
      if gsl_70c_byte != gsl_70c_byte then
        give ""
      end
      if gsl_70c_byte < 0 or gsl_70c_byte > 255 then
        give ""
      end
      if gsl_70c_byte != floor(gsl_70c_byte) then
        give ""
      end
      set gsl_70c_i to gsl_70c_i + 1
    end
    set gsl_70c_i to 0
    let gsl_70c_valid = yes
    while gsl_70c_i < gsl_70c_n
      let gsl_70c_step = utf8_char_step(gsl_70c_b, gsl_70c_n, gsl_70c_i)
      if gsl_70c_step == 0 then
        set gsl_70c_valid to no
        break
      end
      set gsl_70c_i to gsl_70c_i + gsl_70c_step
    end
    if gsl_70c_valid then
      give bytes.text(gsl_70c_b)
    end
    let gsl_70c_out = []
    set gsl_70c_i to 0
    while gsl_70c_i < gsl_70c_n
      let gsl_70c_step = utf8_char_step(gsl_70c_b, gsl_70c_n, gsl_70c_i)
      if gsl_70c_step == 0 then
        set gsl_70c_i to gsl_70c_i + 1
      else
        let gsl_70c_j = 0
        while gsl_70c_j < gsl_70c_step
          set gsl_70c_out to push(gsl_70c_out, gsl_70c_b[gsl_70c_i + gsl_70c_j])
          set gsl_70c_j to gsl_70c_j + 1
        end
        set gsl_70c_i to gsl_70c_i + gsl_70c_step
      end
    end
    give bytes.text(gsl_70c_out)
  end

  to clean_utf8_text(gsl_70c_s)
    if not (is_text(gsl_70c_s)) then
      give ""
    end
    let gsl_70c_buf = bytes.from_text(gsl_70c_s)
    give clean_utf8_bytes_limited(gsl_70c_buf, max_label_chars_value() * 4)
  end

  to codepoint_from_bytes(gsl_70b_b, gsl_70b_i, gsl_70b_step)
    let gsl_70b_b0 = gsl_70b_b[gsl_70b_i]
    if gsl_70b_step == 1 then
      give gsl_70b_b0
    end
    if gsl_70b_step == 2 then
      give (gsl_70b_b0 - 192) * 64 + (gsl_70b_b[gsl_70b_i + 1] - 128)
    end
    if gsl_70b_step == 3 then
      give (gsl_70b_b0 - 224) * 4096 + (gsl_70b_b[gsl_70b_i + 1] - 128) * 64 + (gsl_70b_b[gsl_70b_i + 2] - 128)
    end
    give (gsl_70b_b0 - 240) * 262144 + (gsl_70b_b[gsl_70b_i + 1] - 128) * 4096 + (gsl_70b_b[gsl_70b_i + 2] - 128) * 64 + (gsl_70b_b[gsl_70b_i + 3] - 128)
  end

  to codepoint_from_char(gsl_70_ch)
    let gsl_70_b = bytes.from_text(gsl_70_ch)
    let gsl_70_n = length of gsl_70_b
    if gsl_70_n == 0 then
      give 0
    end
    let gsl_70_step = utf8_char_step(gsl_70_b, gsl_70_n, 0)
    if gsl_70_step == 0 or gsl_70_step != gsl_70_n then
      give -1
    end
    give codepoint_from_bytes(gsl_70_b, 0, gsl_70_step)
  end

  to is_printable_ascii_text(gsl_86_s)
    if not (is_text(gsl_86_s)) then
      give no
    end
    let gsl_86_b = bytes.from_text(gsl_86_s)
    let gsl_86_n = length of gsl_86_b
    let gsl_86_i = 0
    while gsl_86_i < gsl_86_n
      let gsl_86_c = gsl_86_b[gsl_86_i]
      if gsl_86_c < 32 or gsl_86_c > 126 then
        give no
      end
      set gsl_86_i to gsl_86_i + 1
    end
    give yes
  end

  to is_forbidden_codepoint(gsl_71_cp)
    if gsl_71_cp < 0 or gsl_71_cp > 1114111 then
      give yes
    end
    if gsl_71_cp < 32 then
      give yes
    end
    if gsl_71_cp < 127 then
      give no
    end
    if gsl_71_cp == 127 then
      give yes
    end
    if gsl_71_cp < 128 then
      give no
    end
    if gsl_71_cp <= 159 then
      give yes
    end
    if gsl_71_cp < 173 then
      give no
    end
    if gsl_71_cp == 173 then
      give yes
    end
    if gsl_71_cp < 847 then
      give no
    end
    if gsl_71_cp == 847 then
      give yes
    end
    if gsl_71_cp < 1536 then
      give no
    end
    if gsl_71_cp <= 1541 then
      give yes
    end
    if gsl_71_cp < 1564 then
      give no
    end
    if gsl_71_cp == 1564 then
      give yes
    end
    if gsl_71_cp < 1757 then
      give no
    end
    if gsl_71_cp == 1757 then
      give yes
    end
    if gsl_71_cp < 1807 then
      give no
    end
    if gsl_71_cp == 1807 then
      give yes
    end
    if gsl_71_cp < 2192 then
      give no
    end
    if gsl_71_cp <= 2193 then
      give yes
    end
    if gsl_71_cp < 2274 then
      give no
    end
    if gsl_71_cp == 2274 then
      give yes
    end
    if gsl_71_cp < 6158 then
      give no
    end
    if gsl_71_cp == 6158 then
      give yes
    end
    if gsl_71_cp < 8203 then
      give no
    end
    if gsl_71_cp <= 8204 then
      give yes
    end
    if gsl_71_cp < 8206 then
      give no
    end
    if gsl_71_cp <= 8207 then
      give yes
    end
    if gsl_71_cp < 8234 then
      give no
    end
    if gsl_71_cp <= 8238 then
      give yes
    end
    if gsl_71_cp < 8288 then
      give no
    end
    if gsl_71_cp <= 8303 then
      give yes
    end
    if gsl_71_cp < 65279 then
      give no
    end
    if gsl_71_cp == 65279 then
      give yes
    end
    if gsl_71_cp < 65529 then
      give no
    end
    if gsl_71_cp <= 65531 then
      give yes
    end
    if gsl_71_cp < 65533 then
      give no
    end
    if gsl_71_cp == 65533 then
      give yes
    end
    if gsl_71_cp < 69821 then
      give no
    end
    if gsl_71_cp == 69821 then
      give yes
    end
    if gsl_71_cp < 69837 then
      give no
    end
    if gsl_71_cp == 69837 then
      give yes
    end
    if gsl_71_cp < 78896 then
      give no
    end
    if gsl_71_cp <= 78911 then
      give yes
    end
    if gsl_71_cp < 113824 then
      give no
    end
    if gsl_71_cp <= 113827 then
      give yes
    end
    if gsl_71_cp < 119155 then
      give no
    end
    if gsl_71_cp <= 119162 then
      give yes
    end
    if gsl_71_cp < 917504 then
      give no
    end
    if gsl_71_cp <= 917631 then
      give yes
    end
    if gsl_71_cp < 917760 then
      give no
    end
    if gsl_71_cp <= 918015 then
      give yes
    end
    give no
  end

  to is_emoji_zwj_codepoint(gsl_71b_cp)
    if gsl_71b_cp >= 127744 and gsl_71b_cp <= 129791 then
      give yes
    end
    if gsl_71b_cp >= 9728 and gsl_71b_cp <= 10175 then
      give yes
    end
    if gsl_71b_cp >= 11013 and gsl_71b_cp <= 11015 then
      give yes
    end
    give no
  end

  to is_zwj_script_codepoint(gsl_71c_cp)
    if is_forbidden_codepoint(gsl_71c_cp) then
      give no
    end
    if gsl_71c_cp >= 1536 and gsl_71c_cp <= 2303 then
      give yes
    end
    if gsl_71c_cp >= 2304 and gsl_71c_cp <= 4255 then
      give yes
    end
    if gsl_71c_cp >= 6016 and gsl_71c_cp <= 6319 then
      give yes
    end
    if gsl_71c_cp >= 64336 and gsl_71c_cp <= 65023 then
      give yes
    end
    if gsl_71c_cp >= 65136 and gsl_71c_cp <= 65279 then
      give yes
    end
    give no
  end

  to is_cluster_mark_codepoint(gsl_71m_cp)
    // Canonical merged combining-mark ranges (each range appears once).
    if gsl_71m_cp < 768 then
      give no
    end
    if gsl_71m_cp >= 127995 then
      if gsl_71m_cp >= 127995 and gsl_71m_cp <= 127999 then
        give yes
      end
      if gsl_71m_cp >= 917760 and gsl_71m_cp <= 918015 then
        give yes
      end
      give no
    end
    if gsl_71m_cp > 65071 then
      give no
    end
    if gsl_71m_cp >= 768 and gsl_71m_cp <= 879 then
      give yes
    end
    if gsl_71m_cp >= 1155 and gsl_71m_cp <= 1161 then
      give yes
    end
    if gsl_71m_cp >= 1425 and gsl_71m_cp <= 1479 then
      give yes
    end
    if gsl_71m_cp >= 1552 and gsl_71m_cp <= 1562 then
      give yes
    end
    if gsl_71m_cp >= 1611 and gsl_71m_cp <= 1631 then
      give yes
    end
    if gsl_71m_cp == 1648 then
      give yes
    end
    if gsl_71m_cp >= 1750 and gsl_71m_cp <= 1773 then
      give yes
    end
    if gsl_71m_cp >= 1809 and gsl_71m_cp <= 1866 then
      give yes
    end
    if gsl_71m_cp >= 1958 and gsl_71m_cp <= 1968 then
      give yes
    end
    if gsl_71m_cp >= 2027 and gsl_71m_cp <= 2035 then
      give yes
    end
    if gsl_71m_cp >= 2070 and gsl_71m_cp <= 2093 then
      give yes
    end
    if gsl_71m_cp >= 2137 and gsl_71m_cp <= 2139 then
      give yes
    end
    if gsl_71m_cp >= 2275 and gsl_71m_cp <= 2307 then
      give yes
    end
    if gsl_71m_cp >= 2362 and gsl_71m_cp <= 2391 then
      give yes
    end
    if gsl_71m_cp >= 2402 and gsl_71m_cp <= 2403 then
      give yes
    end
    if gsl_71m_cp >= 2433 and gsl_71m_cp <= 2435 then
      give yes
    end
    if gsl_71m_cp >= 2492 and gsl_71m_cp <= 2500 then
      give yes
    end
    if gsl_71m_cp >= 2503 and gsl_71m_cp <= 2510 then
      give yes
    end
    if gsl_71m_cp == 2519 then
      give yes
    end
    if gsl_71m_cp >= 2530 and gsl_71m_cp <= 2531 then
      give yes
    end
    if gsl_71m_cp == 2558 then
      give yes
    end
    if gsl_71m_cp >= 2561 and gsl_71m_cp <= 2563 then
      give yes
    end
    if gsl_71m_cp >= 2620 and gsl_71m_cp <= 2634 then
      give yes
    end
    if gsl_71m_cp == 2637 then
      give yes
    end
    if gsl_71m_cp == 2641 then
      give yes
    end
    if gsl_71m_cp >= 2672 and gsl_71m_cp <= 2677 then
      give yes
    end
    if gsl_71m_cp >= 2689 and gsl_71m_cp <= 2691 then
      give yes
    end
    if gsl_71m_cp >= 2748 and gsl_71m_cp <= 2765 then
      give yes
    end
    if gsl_71m_cp >= 2786 and gsl_71m_cp <= 2787 then
      give yes
    end
    if gsl_71m_cp >= 2810 and gsl_71m_cp <= 2815 then
      give yes
    end
    if gsl_71m_cp >= 2817 and gsl_71m_cp <= 2822 then
      give yes
    end
    if gsl_71m_cp >= 2876 and gsl_71m_cp <= 2888 then
      give yes
    end
    if gsl_71m_cp >= 2891 and gsl_71m_cp <= 2893 then
      give yes
    end
    if gsl_71m_cp >= 2902 and gsl_71m_cp <= 2903 then
      give yes
    end
    if gsl_71m_cp >= 2911 and gsl_71m_cp <= 2915 then
      give yes
    end
    if gsl_71m_cp >= 2946 and gsl_71m_cp <= 2947 then
      give yes
    end
    if gsl_71m_cp >= 3006 and gsl_71m_cp <= 3010 then
      give yes
    end
    if gsl_71m_cp >= 3014 and gsl_71m_cp <= 3021 then
      give yes
    end
    if gsl_71m_cp == 3031 then
      give yes
    end
    if gsl_71m_cp >= 3132 and gsl_71m_cp <= 3144 then
      give yes
    end
    if gsl_71m_cp >= 3260 and gsl_71m_cp <= 3268 then
      give yes
    end
    if gsl_71m_cp >= 3276 and gsl_71m_cp <= 3277 then
      give yes
    end
    if gsl_71m_cp >= 3298 and gsl_71m_cp <= 3299 then
      give yes
    end
    if gsl_71m_cp >= 3390 and gsl_71m_cp <= 3405 then
      give yes
    end
    if gsl_71m_cp >= 3530 and gsl_71m_cp <= 3551 then
      give yes
    end
    if gsl_71m_cp >= 3633 and gsl_71m_cp <= 3655 then
      give yes
    end
    if gsl_71m_cp >= 3761 and gsl_71m_cp <= 3772 then
      give yes
    end
    if gsl_71m_cp >= 3864 and gsl_71m_cp <= 3893 then
      give yes
    end
    if gsl_71m_cp >= 3953 and gsl_71m_cp <= 3972 then
      give yes
    end
    if gsl_71m_cp >= 3974 and gsl_71m_cp <= 3975 then
      give yes
    end
    if gsl_71m_cp >= 4038 and gsl_71m_cp <= 4158 then
      give yes
    end
    if gsl_71m_cp >= 4229 and gsl_71m_cp <= 4237 then
      give yes
    end
    if gsl_71m_cp >= 4308 and gsl_71m_cp <= 4340 then
      give yes
    end
    if gsl_71m_cp >= 4957 and gsl_71m_cp <= 4959 then
      give yes
    end
    if gsl_71m_cp >= 6823 and gsl_71m_cp <= 6980 then
      give yes
    end
    if gsl_71m_cp >= 7019 and gsl_71m_cp <= 7027 then
      give yes
    end
    if gsl_71m_cp >= 7040 and gsl_71m_cp <= 7041 then
      give yes
    end
    if gsl_71m_cp >= 7074 and gsl_71m_cp <= 7085 then
      give yes
    end
    if gsl_71m_cp >= 7142 and gsl_71m_cp <= 7155 then
      give yes
    end
    if gsl_71m_cp >= 7204 and gsl_71m_cp <= 7211 then
      give yes
    end
    if gsl_71m_cp >= 7220 and gsl_71m_cp <= 7221 then
      give yes
    end
    if gsl_71m_cp >= 7276 and gsl_71m_cp <= 7302 then
      give yes
    end
    if gsl_71m_cp >= 7376 and gsl_71m_cp <= 7417 then
      give yes
    end
    if gsl_71m_cp >= 7616 and gsl_71m_cp <= 7679 then
      give yes
    end
    if gsl_71m_cp >= 8400 and gsl_71m_cp <= 8447 then
      give yes
    end
    if gsl_71m_cp >= 11503 and gsl_71m_cp <= 11505 then
      give yes
    end
    if gsl_71m_cp >= 11647 and gsl_71m_cp <= 11649 then
      give yes
    end
    if gsl_71m_cp >= 12330 and gsl_71m_cp <= 12335 then
      give yes
    end
    if gsl_71m_cp >= 12441 and gsl_71m_cp <= 12442 then
      give yes
    end
    if gsl_71m_cp >= 42607 and gsl_71m_cp <= 42620 then
      give yes
    end
    if gsl_71m_cp >= 43010 and gsl_71m_cp <= 43052 then
      give yes
    end
    if gsl_71m_cp >= 65024 and gsl_71m_cp <= 65039 then
      give yes
    end
    if gsl_71m_cp >= 65056 and gsl_71m_cp <= 65071 then
      give yes
    end
    if gsl_71m_cp >= 127995 and gsl_71m_cp <= 127999 then
      give yes
    end
    if gsl_71m_cp >= 917760 and gsl_71m_cp <= 918015 then
      give yes
    end
    give no
  end
  to skip_osc_sequence(gsl_72o_cps, gsl_72o_start)
    let gsl_72o_i = gsl_72o_start
    let gsl_72o_n = length of gsl_72o_cps
    while gsl_72o_i < gsl_72o_n
      let gsl_72o_cp = gsl_72o_cps[gsl_72o_i]
      if gsl_72o_cp == 7 or gsl_72o_cp == 156 then
        give gsl_72o_i + 1
      end
      if gsl_72o_cp == 27 then
        if gsl_72o_i + 1 < gsl_72o_n then
          if gsl_72o_cps[gsl_72o_i + 1] == 92 then
            give gsl_72o_i + 2
          end
        end
      end
      set gsl_72o_i to gsl_72o_i + 1
    end
    give gsl_72o_i
  end

  to skip_control_string(gsl_72c_cps, gsl_72c_start)
    let gsl_72c_i = gsl_72c_start
    let gsl_72c_n = length of gsl_72c_cps
    while gsl_72c_i < gsl_72c_n
      let gsl_72c_cp = gsl_72c_cps[gsl_72c_i]
      if gsl_72c_cp == 156 then
        give gsl_72c_i + 1
      end
      if gsl_72c_cp == 27 then
        if gsl_72c_i + 1 < gsl_72c_n then
          if gsl_72c_cps[gsl_72c_i + 1] == 92 then
            give gsl_72c_i + 2
          end
        end
      end
      set gsl_72c_i to gsl_72c_i + 1
    end
    give gsl_72c_i
  end

  to trim_cluster_base(gsl_72tc_cluster)
    // Returns the base codepoint of an oversized cluster when it is safe to
    // keep (no joiners, regional indicators, variation selectors, or escapes),
    // otherwise "" so the whole cluster is dropped.
    if length of gsl_72tc_cluster == 0 then
      give ""
    end
    let gsl_72tc_n = length of gsl_72tc_cluster
    let gsl_72tc_i = 0
    while gsl_72tc_i < gsl_72tc_n
      let gsl_72tc_cp = codepoint_from_char(text.slice(gsl_72tc_cluster, gsl_72tc_i, 1))
      if gsl_72tc_cp < 0 then
        give ""
      end
      if gsl_72tc_cp == 8205 or gsl_72tc_cp == 8419 or gsl_72tc_cp == 27 or gsl_72tc_cp == 155 or gsl_72tc_cp == 157 or gsl_72tc_cp == 144 or gsl_72tc_cp == 152 or gsl_72tc_cp == 158 or gsl_72tc_cp == 159 then
        give ""
      end
      if gsl_72tc_cp >= 127462 and gsl_72tc_cp <= 127487 then
        give ""
      end
      if gsl_72tc_cp >= 65024 and gsl_72tc_cp <= 65039 then
        give ""
      end
      if gsl_72tc_cp >= 127995 and gsl_72tc_cp <= 127999 then
        give ""
      end
      if gsl_72tc_cp >= 917760 and gsl_72tc_cp <= 918015 then
        give ""
      end
      set gsl_72tc_i to gsl_72tc_i + 1
    end
    let gsl_72tc_first = codepoint_from_char(text.slice(gsl_72tc_cluster, 0, 1))
    if is_cluster_mark_codepoint(gsl_72tc_first) then
      give ""
    end
    give text.slice(gsl_72tc_cluster, 0, 1)
  end

  to trim_text_chars(gsl_72t_s, gsl_72t_lim)
    let gsl_72t_lim_n = gsl_72t_lim
    if gsl_72t_lim_n <= 0 then
      give ""
    end
    if length of gsl_72t_s <= gsl_72t_lim_n then
      give gsl_72t_s
    end
    let gsl_72t_clusters = text.graphemes(gsl_72t_s)
    let gsl_72t_out = []
    let gsl_72t_used = 0
    let gsl_72t_i = 0
    let gsl_72t_cn = length of gsl_72t_clusters
    while gsl_72t_i < gsl_72t_cn
      let gsl_72t_c = gsl_72t_clusters[gsl_72t_i]
      let gsl_72t_clen = length of gsl_72t_c
      if gsl_72t_used + gsl_72t_clen <= gsl_72t_lim_n then
        set gsl_72t_out to push(gsl_72t_out, gsl_72t_c)
        set gsl_72t_used to gsl_72t_used + gsl_72t_clen
        set gsl_72t_i to gsl_72t_i + 1
      else
        if gsl_72t_used == 0 then
          let gsl_72t_base = trim_cluster_base(gsl_72t_c)
          if length of gsl_72t_base > 0 and length of gsl_72t_base <= gsl_72t_lim_n then
            set gsl_72t_out to push(gsl_72t_out, gsl_72t_base)
          end
        end
        break
      end
    end
    give join(gsl_72t_out, "")
  end

  to is_plain_safe_codepoint(gsl_72f_cp)
    if gsl_72f_cp >= 32 and gsl_72f_cp <= 126 then
      give yes
    end
    // Common printable scripts with no controls, combining marks, bidi
    // overrides, or ZWJ/variation selectors. Anything else takes the full
    // sanitizer path.
    if gsl_72f_cp >= 192 and gsl_72f_cp <= 383 and gsl_72f_cp != 173 then
      give yes
    end
    if (gsl_72f_cp >= 1024 and gsl_72f_cp < 1155) or (gsl_72f_cp > 1161 and gsl_72f_cp <= 1279) then
      give yes
    end
    if gsl_72f_cp >= 12353 and gsl_72f_cp <= 12438 then
      give yes
    end
    if gsl_72f_cp >= 12449 and gsl_72f_cp <= 12538 then
      give yes
    end
    if gsl_72f_cp >= 19968 and gsl_72f_cp <= 40959 then
      give yes
    end
    if gsl_72f_cp >= 44032 and gsl_72f_cp <= 55203 then
      give yes
    end
    if gsl_72f_cp >= 65281 and gsl_72f_cp <= 65374 then
      give yes
    end
    give no
  end

  to is_plain_safe_text(gsl_72f_s)
    if not (is_text(gsl_72f_s)) then
      give no
    end
    let gsl_72f_buf = bytes.from_text(gsl_72f_s)
    let gsl_72f_n = length of gsl_72f_buf
    let gsl_72f_pos = 0
    while gsl_72f_pos < gsl_72f_n
      let gsl_72f_st = utf8_char_step(gsl_72f_buf, gsl_72f_n, gsl_72f_pos)
      if gsl_72f_st == 0 then
        give no
      end
      let gsl_72f_cp = codepoint_from_bytes(gsl_72f_buf, gsl_72f_pos, gsl_72f_st)
      if not (is_plain_safe_codepoint(gsl_72f_cp)) then
        give no
      end
      set gsl_72f_pos to gsl_72f_pos + gsl_72f_st
    end
    give yes
  end

  to is_unchanged_safe_text(gsl_72u_s)
    // Linear validation fast path for already-display-safe text containing
    // emoji/ZWJ clusters. Mirrors the full sanitizer's acceptance rules so any
    // string accepted here would be returned unchanged by the slow path.
    if not (is_text(gsl_72u_s)) then
      give no
    end
    let gsl_72u_b = bytes.from_text(gsl_72u_s)
    let gsl_72u_n = length of gsl_72u_b
    let gsl_72u_pos = 0
    let gsl_72u_prev = -1
    let gsl_72u_zwj = 0
    let gsl_72u_script = 0
    let gsl_72u_emoji = no
    let gsl_72u_marks = 0
    while gsl_72u_pos < gsl_72u_n
      let gsl_72u_st = utf8_char_step(gsl_72u_b, gsl_72u_n, gsl_72u_pos)
      if gsl_72u_st == 0 then
        give no
      end
      let gsl_72u_cp = codepoint_from_bytes(gsl_72u_b, gsl_72u_pos, gsl_72u_st)
      if gsl_72u_cp == 27 or gsl_72u_cp == 155 or gsl_72u_cp == 157 or gsl_72u_cp == 144 or gsl_72u_cp == 152 or gsl_72u_cp == 158 or gsl_72u_cp == 159 then
        give no
      end
      if gsl_72u_cp == 9 or gsl_72u_cp == 10 or gsl_72u_cp == 13 or gsl_72u_cp == 133 or gsl_72u_cp == 8232 or gsl_72u_cp == 8233 then
        give no
      end
      if gsl_72u_cp == 8205 then
        let gsl_72u_keep = no
        if gsl_72u_pos > 0 and gsl_72u_pos + gsl_72u_st < gsl_72u_n then
          let gsl_72u_ni = gsl_72u_pos + gsl_72u_st
          let gsl_72u_nst = utf8_char_step(gsl_72u_b, gsl_72u_n, gsl_72u_ni)
          if gsl_72u_nst > 0 then
            let gsl_72u_ncp = codepoint_from_bytes(gsl_72u_b, gsl_72u_ni, gsl_72u_nst)
            if gsl_72u_emoji and gsl_72u_zwj > 0 and gsl_72u_zwj < max_zwj_emoji_components_value() and is_emoji_zwj_codepoint(gsl_72u_ncp) then
              set gsl_72u_keep to yes
            end
            if gsl_72u_script > 0 and gsl_72u_script < max_zwj_emoji_components_value() and is_zwj_script_codepoint(gsl_72u_prev) and is_zwj_script_codepoint(gsl_72u_ncp) then
              set gsl_72u_keep to yes
            end
          end
        end
        if not gsl_72u_keep then
          give no
        end
        // A kept ZWJ emits a non-mark codepoint, resetting the merge run.
        set gsl_72u_marks to 0
      else
        if is_forbidden_codepoint(gsl_72u_cp) then
          give no
        end
        if is_emoji_zwj_codepoint(gsl_72u_cp) then
          if gsl_72u_prev == 8205 then
            set gsl_72u_zwj to gsl_72u_zwj + 1
          else
            set gsl_72u_zwj to 1
          end
          set gsl_72u_emoji to yes
          set gsl_72u_script to 0
        else
          if gsl_72u_cp != 8419 and not (gsl_72u_cp >= 65024 and gsl_72u_cp <= 65039) and not (gsl_72u_cp >= 127995 and gsl_72u_cp <= 127999) then
            set gsl_72u_zwj to 0
            set gsl_72u_emoji to no
          end
          if is_zwj_script_codepoint(gsl_72u_cp) then
            set gsl_72u_script to gsl_72u_script + 1
          else
            set gsl_72u_script to 0
          end
        end
        if is_cluster_mark_codepoint(gsl_72u_cp) then
          set gsl_72u_marks to gsl_72u_marks + 1
          if gsl_72u_marks > max_combining_marks_value() then
            give no
          end
        else
          set gsl_72u_marks to 0
        end
      end
      set gsl_72u_prev to gsl_72u_cp
      set gsl_72u_pos to gsl_72u_pos + gsl_72u_st
    end
    give yes
  end

  to ascii_skip_terminated_bytes(gsl_72ab_b, gsl_72ab_n, gsl_72ab_start, gsl_72ab_bel)
    let gsl_72ab_i = gsl_72ab_start
    while gsl_72ab_i < gsl_72ab_n
      let gsl_72ab_c = gsl_72ab_b[gsl_72ab_i]
      if gsl_72ab_c >= 128 then
        give {ascii: no, complete: no, stop: gsl_72ab_i}
      end
      if gsl_72ab_bel and gsl_72ab_c == 7 then
        give {ascii: yes, complete: yes, stop: gsl_72ab_i + 1}
      end
      if gsl_72ab_c == 27 then
        if gsl_72ab_i + 1 >= gsl_72ab_n then
          give {ascii: yes, complete: no, stop: gsl_72ab_n}
        end
        let gsl_72ab_nx = gsl_72ab_b[gsl_72ab_i + 1]
        if gsl_72ab_nx >= 128 then
          give {ascii: no, complete: no, stop: gsl_72ab_i}
        end
        if gsl_72ab_nx == 92 then
          give {ascii: yes, complete: yes, stop: gsl_72ab_i + 2}
        end
      end
      set gsl_72ab_i to gsl_72ab_i + 1
    end
    give {ascii: yes, complete: no, stop: gsl_72ab_n}
  end

  to ascii_escape_skip_bytes(gsl_72ae_b, gsl_72ae_n, gsl_72ae_start)
    let gsl_72ae_i = gsl_72ae_start + 1
    if gsl_72ae_i >= gsl_72ae_n then
      give {ascii: yes, complete: no, stop: gsl_72ae_n}
    end
    let gsl_72ae_c1 = gsl_72ae_b[gsl_72ae_i]
    if gsl_72ae_c1 >= 128 then
      give {ascii: no, complete: no, stop: gsl_72ae_i}
    end
    if gsl_72ae_c1 == 91 then
      set gsl_72ae_i to gsl_72ae_i + 1
      while gsl_72ae_i < gsl_72ae_n
        let gsl_72ae_p = gsl_72ae_b[gsl_72ae_i]
        if gsl_72ae_p < 32 or gsl_72ae_p > 63 then
          break
        end
        set gsl_72ae_i to gsl_72ae_i + 1
      end
      if gsl_72ae_i >= gsl_72ae_n then
        give {ascii: yes, complete: no, stop: gsl_72ae_n}
      end
      let gsl_72ae_f = gsl_72ae_b[gsl_72ae_i]
      if gsl_72ae_f >= 128 then
        give {ascii: no, complete: no, stop: gsl_72ae_i}
      end
      if gsl_72ae_f >= 64 and gsl_72ae_f <= 126 then
        give {ascii: yes, complete: yes, stop: gsl_72ae_i + 1}
      end
      give {ascii: yes, complete: yes, stop: gsl_72ae_i}
    end
    if gsl_72ae_c1 == 93 then
      give ascii_skip_terminated_bytes(gsl_72ae_b, gsl_72ae_n, gsl_72ae_start + 2, yes)
    end
    if gsl_72ae_c1 == 80 or gsl_72ae_c1 == 88 or gsl_72ae_c1 == 94 or gsl_72ae_c1 == 95 then
      give ascii_skip_terminated_bytes(gsl_72ae_b, gsl_72ae_n, gsl_72ae_start + 2, no)
    end
    let gsl_72ae_j = gsl_72ae_i
    while gsl_72ae_j < gsl_72ae_n
      let gsl_72ae_q = gsl_72ae_b[gsl_72ae_j]
      if gsl_72ae_q < 32 or gsl_72ae_q > 47 then
        break
      end
      set gsl_72ae_j to gsl_72ae_j + 1
    end
    if gsl_72ae_j >= gsl_72ae_n then
      give {ascii: yes, complete: no, stop: gsl_72ae_n}
    end
    let gsl_72ae_g = gsl_72ae_b[gsl_72ae_j]
    if gsl_72ae_g >= 128 then
      give {ascii: no, complete: no, stop: gsl_72ae_j}
    end
    if gsl_72ae_g >= 48 and gsl_72ae_g <= 126 then
      give {ascii: yes, complete: yes, stop: gsl_72ae_j + 1}
    end
    give {ascii: yes, complete: yes, stop: gsl_72ae_j}
  end

  to only_forbidden_text(gsl_72of_s)
    if not (is_text(gsl_72of_s)) then
      give {ok: no}
    end
    let gsl_72of_b = bytes.from_text(gsl_72of_s)
    let gsl_72of_n = length of gsl_72of_b
    let gsl_72of_pos = 0
    while gsl_72of_pos < gsl_72of_n
      // Use the shared strict UTF-8 decoder so this fast path cannot accept
      // malformed or overlong sequences that the slow path would repair.
      let gsl_72of_st = utf8_char_step(gsl_72of_b, gsl_72of_n, gsl_72of_pos)
      if gsl_72of_st == 0 then
        give {ok: no}
      end
      let gsl_72of_cp = codepoint_from_bytes(gsl_72of_b, gsl_72of_pos, gsl_72of_st)
      // Whitespace controls become spaces rather than vanishing.
      if gsl_72of_cp == 9 or gsl_72of_cp == 10 or gsl_72of_cp == 13 or gsl_72of_cp == 133 or gsl_72of_cp == 8232 or gsl_72of_cp == 8233 then
        give {ok: no}
      end
      if not (is_forbidden_codepoint(gsl_72of_cp)) then
        give {ok: no}
      end
      set gsl_72of_pos to gsl_72of_pos + gsl_72of_st
    end
    give {ok: yes}
  end

  to sanitize_ascii_fast(gsl_72af_s, gsl_72af_lim)
    if not (is_text(gsl_72af_s)) then
      give {ok: no, text: ""}
    end
    let gsl_72af_b = bytes.from_text(gsl_72af_s)
    let gsl_72af_n = length of gsl_72af_b
    let gsl_72af_out = []
    let gsl_72af_used = 0
    let gsl_72af_pos = 0
    while gsl_72af_pos < gsl_72af_n
      let gsl_72af_b0 = gsl_72af_b[gsl_72af_pos]
      if gsl_72af_b0 >= 128 then
        give {ok: no, text: ""}
      end
      if gsl_72af_b0 >= 32 and gsl_72af_b0 <= 126 then
        if gsl_72af_used < gsl_72af_lim then
          set gsl_72af_out to push(gsl_72af_out, gsl_72af_b0)
          set gsl_72af_used to gsl_72af_used + 1
        end
        set gsl_72af_pos to gsl_72af_pos + 1
      else
        if gsl_72af_b0 == 27 then
          let gsl_72af_esc = ascii_escape_skip_bytes(gsl_72af_b, gsl_72af_n, gsl_72af_pos)
          if not gsl_72af_esc.ascii then
            give {ok: no, text: ""}
          end
          if gsl_72af_esc.stop <= gsl_72af_pos then
            set gsl_72af_pos to gsl_72af_pos + 1
          else
            set gsl_72af_pos to gsl_72af_esc.stop
          end
        else
          if gsl_72af_b0 == 9 or gsl_72af_b0 == 10 or gsl_72af_b0 == 13 then
            if gsl_72af_used < gsl_72af_lim then
              set gsl_72af_out to push(gsl_72af_out, 32)
              set gsl_72af_used to gsl_72af_used + 1
            end
          end
          set gsl_72af_pos to gsl_72af_pos + 1
        end
      end
    end
    give {ok: yes, text: bytes.text(gsl_72af_out)}
  end

  to sanitize_ascii_marks_fast(gsl_72am_s, gsl_72am_lim)
    if not (is_text(gsl_72am_s)) then
      give {ok: no, text: ""}
    end
    let gsl_72am_b = bytes.from_text(gsl_72am_s)
    let gsl_72am_n = length of gsl_72am_b
    let gsl_72am_out = []
    let gsl_72am_pos = 0
    let gsl_72am_marks = 0
    while gsl_72am_pos < gsl_72am_n
      let gsl_72am_b0 = gsl_72am_b[gsl_72am_pos]
      if gsl_72am_b0 >= 32 and gsl_72am_b0 <= 126 then
        set gsl_72am_out to push(gsl_72am_out, gsl_72am_b0)
        set gsl_72am_marks to 0
        set gsl_72am_pos to gsl_72am_pos + 1
      else
        // Strict UTF-8 validation must match the slow sanitizer exactly.
        let gsl_72am_st = utf8_char_step(gsl_72am_b, gsl_72am_n, gsl_72am_pos)
        if gsl_72am_st == 0 then
          give {ok: no, text: ""}
        end
        let gsl_72am_cp = codepoint_from_bytes(gsl_72am_b, gsl_72am_pos, gsl_72am_st)
        // Every forbidden codepoint (including U+034F and the variation
        // selectors) must fall through to the slow sanitizer so it is dropped.
        if is_forbidden_codepoint(gsl_72am_cp) then
          give {ok: no, text: ""}
        end
        if not (is_cluster_mark_codepoint(gsl_72am_cp)) then
          give {ok: no, text: ""}
        end
        set gsl_72am_marks to gsl_72am_marks + 1
        if gsl_72am_marks <= max_combining_marks_value() then
          let gsl_72am_j = 0
          while gsl_72am_j < gsl_72am_st
            set gsl_72am_out to push(gsl_72am_out, gsl_72am_b[gsl_72am_pos + gsl_72am_j])
            set gsl_72am_j to gsl_72am_j + 1
          end
        end
        set gsl_72am_pos to gsl_72am_pos + gsl_72am_st
      end
    end
    give {ok: yes, text: trim_text_chars(bytes.text(gsl_72am_out), gsl_72am_lim)}
  end

  to sanitize_limited_once(gsl_72_value, gsl_72_limit)
    let gsl_72_lim = clamp_whole(gsl_72_limit, 0, 0, max_label_chars_value())
    if gsl_72_lim <= 0 then
      give ""
    end
    // Scan a bounded prefix beyond the final output budget so a long run of
    // stripped controls cannot erase visible text that follows it. Multi-chunk
    // inputs are handled by sanitize_limited below.
    let gsl_72_scan_lim = max_label_chars_value()
    let gsl_72_s = coerce_text_limited(gsl_72_value, gsl_72_scan_lim)
    if is_printable_ascii_text(gsl_72_s) then
      give trim_text_chars(gsl_72_s, gsl_72_lim)
    end
    let gsl_72_fast_ascii = sanitize_ascii_fast(gsl_72_s, gsl_72_lim)
    if gsl_72_fast_ascii.ok then
      give gsl_72_fast_ascii.text
    end
    let gsl_72_fast_forbidden = only_forbidden_text(gsl_72_s)
    if gsl_72_fast_forbidden.ok then
      give ""
    end
    if is_plain_safe_text(gsl_72_s) then
      give trim_text_chars(gsl_72_s, gsl_72_lim)
    end
    let gsl_72_fast_marks = sanitize_ascii_marks_fast(gsl_72_s, gsl_72_lim)
    if gsl_72_fast_marks.ok then
      give gsl_72_fast_marks.text
    end
    if length of gsl_72_s <= gsl_72_lim and is_unchanged_safe_text(gsl_72_s) then
      give gsl_72_s
    end
    set gsl_72_s to clean_utf8_text(gsl_72_s)
    if is_printable_ascii_text(gsl_72_s) then
      give trim_text_chars(gsl_72_s, gsl_72_lim)
    end
    let gsl_72_buf = bytes.from_text(gsl_72_s)
    let gsl_72_bn = length of gsl_72_buf
    let gsl_72_cps = []
    let gsl_72_bstart = []
    let gsl_72_bstep = []
    let gsl_72_bpos = 0
    while gsl_72_bpos < gsl_72_bn
      let gsl_72_st = utf8_char_step(gsl_72_buf, gsl_72_bn, gsl_72_bpos)
      if gsl_72_st <= 0 then
        set gsl_72_bpos to gsl_72_bpos + 1
      else
        set gsl_72_cps to push(gsl_72_cps, codepoint_from_bytes(gsl_72_buf, gsl_72_bpos, gsl_72_st))
        set gsl_72_bstart to push(gsl_72_bstart, gsl_72_bpos)
        set gsl_72_bstep to push(gsl_72_bstep, gsl_72_st)
        set gsl_72_bpos to gsl_72_bpos + gsl_72_st
      end
    end
    let gsl_72_n = length of gsl_72_cps
    let gsl_72_out = []
    let gsl_72_zwj_chain = 0
    let gsl_72_script_chain = 0
    let gsl_72_last_emoji = no
    let gsl_72_mark_run = 0
    let gsl_72_i = 0
    while gsl_72_i < gsl_72_n
      let gsl_72_cp = gsl_72_cps[gsl_72_i]
      let gsl_72_emit_i = gsl_72_i
      let gsl_72_do_emit = no
      if gsl_72_cp == 27 then
        set gsl_72_i to gsl_72_i + 1
        if gsl_72_i < gsl_72_n then
          if gsl_72_cps[gsl_72_i] == 91 then
            set gsl_72_i to gsl_72_i + 1
            while gsl_72_i < gsl_72_n and gsl_72_cps[gsl_72_i] >= 32 and gsl_72_cps[gsl_72_i] <= 63
              set gsl_72_i to gsl_72_i + 1
            end
            if gsl_72_i < gsl_72_n then
              if gsl_72_cps[gsl_72_i] >= 64 and gsl_72_cps[gsl_72_i] <= 126 then
                set gsl_72_i to gsl_72_i + 1
              end
            end
          else
            if gsl_72_cps[gsl_72_i] == 93 then
              set gsl_72_i to skip_osc_sequence(gsl_72_cps, gsl_72_i + 1)
            else
              if gsl_72_cps[gsl_72_i] == 80 or gsl_72_cps[gsl_72_i] == 88 or gsl_72_cps[gsl_72_i] == 94 or gsl_72_cps[gsl_72_i] == 95 then
                set gsl_72_i to skip_control_string(gsl_72_cps, gsl_72_i + 1)
              else
                let gsl_72_j = gsl_72_i
                while gsl_72_j < gsl_72_n and gsl_72_cps[gsl_72_j] >= 32 and gsl_72_cps[gsl_72_j] <= 47
                  set gsl_72_j to gsl_72_j + 1
                end
                if gsl_72_j < gsl_72_n then
                  if gsl_72_cps[gsl_72_j] >= 48 and gsl_72_cps[gsl_72_j] <= 126 then
                    set gsl_72_i to gsl_72_j + 1
                  else
                    set gsl_72_i to gsl_72_j
                  end
                else
                  set gsl_72_i to gsl_72_j
                end
              end
            end
          end
        end
      else
        if gsl_72_cp == 155 then
          set gsl_72_i to gsl_72_i + 1
          while gsl_72_i < gsl_72_n and gsl_72_cps[gsl_72_i] >= 32 and gsl_72_cps[gsl_72_i] <= 63
            set gsl_72_i to gsl_72_i + 1
          end
          if gsl_72_i < gsl_72_n then
            if gsl_72_cps[gsl_72_i] >= 64 and gsl_72_cps[gsl_72_i] <= 126 then
              set gsl_72_i to gsl_72_i + 1
            end
          end
        else
          if gsl_72_cp == 157 then
            set gsl_72_i to skip_osc_sequence(gsl_72_cps, gsl_72_i + 1)
          else
            if gsl_72_cp == 144 or gsl_72_cp == 152 or gsl_72_cp == 158 or gsl_72_cp == 159 then
              set gsl_72_i to skip_control_string(gsl_72_cps, gsl_72_i + 1)
            else
              if gsl_72_cp == 9 or gsl_72_cp == 10 or gsl_72_cp == 13 or gsl_72_cp == 133 or gsl_72_cp == 8232 or gsl_72_cp == 8233 then
                set gsl_72_out to push(gsl_72_out, 32)
                set gsl_72_mark_run to 0
                set gsl_72_zwj_chain to 0
                set gsl_72_last_emoji to no
                set gsl_72_script_chain to 0
                set gsl_72_i to gsl_72_i + 1
              else
                if gsl_72_cp == 8205 then
                  let gsl_72_keep_zwj = no
                  if gsl_72_i > 0 and gsl_72_i + 1 < gsl_72_n then
                    if gsl_72_last_emoji and gsl_72_zwj_chain > 0 and gsl_72_zwj_chain < max_zwj_emoji_components_value() and is_emoji_zwj_codepoint(gsl_72_cps[gsl_72_i + 1]) then
                      set gsl_72_keep_zwj to yes
                    end
                    if gsl_72_script_chain > 0 and gsl_72_script_chain < max_zwj_emoji_components_value() and is_zwj_script_codepoint(gsl_72_cps[gsl_72_i - 1]) and is_zwj_script_codepoint(gsl_72_cps[gsl_72_i + 1]) then
                      set gsl_72_keep_zwj to yes
                    end
                  end
                  if gsl_72_keep_zwj then
                    set gsl_72_do_emit to yes
                  end
                  set gsl_72_i to gsl_72_i + 1
                else
                  if is_forbidden_codepoint(gsl_72_cp) then
                    // Dropped controls vanish, so surrounding combining marks
                    // merge into one cluster: keep the mark run counter intact.
                    set gsl_72_zwj_chain to 0
                    set gsl_72_last_emoji to no
                    set gsl_72_script_chain to 0
                    set gsl_72_i to gsl_72_i + 1
                  else
                    if is_emoji_zwj_codepoint(gsl_72_cp) then
                      if gsl_72_i > 0 and gsl_72_cps[gsl_72_i - 1] == 8205 then
                        set gsl_72_zwj_chain to gsl_72_zwj_chain + 1
                      else
                        set gsl_72_zwj_chain to 1
                      end
                      set gsl_72_last_emoji to yes
                      set gsl_72_script_chain to 0
                    else
                      if gsl_72_cp != 8419 and not (gsl_72_cp >= 65024 and gsl_72_cp <= 65039) and not (gsl_72_cp >= 127995 and gsl_72_cp <= 127999) then
                        set gsl_72_zwj_chain to 0
                        set gsl_72_last_emoji to no
                      end
                      if is_zwj_script_codepoint(gsl_72_cp) then
                        set gsl_72_script_chain to gsl_72_script_chain + 1
                      else
                        set gsl_72_script_chain to 0
                      end
                    end
                    set gsl_72_do_emit to yes
                    set gsl_72_i to gsl_72_i + 1
                  end
                end
              end
            end
          end
        end
      end
      if gsl_72_do_emit then
        let gsl_72_emit_cp = gsl_72_cps[gsl_72_emit_i]
        let gsl_72_emit_ok = yes
        if is_cluster_mark_codepoint(gsl_72_emit_cp) then
          set gsl_72_mark_run to gsl_72_mark_run + 1
          if gsl_72_mark_run > max_combining_marks_value() then
            set gsl_72_emit_ok to no
          end
        else
          set gsl_72_mark_run to 0
        end
        if gsl_72_emit_ok then
          let gsl_72_eb = gsl_72_bstart[gsl_72_emit_i]
          let gsl_72_es = gsl_72_bstep[gsl_72_emit_i]
          let gsl_72_ej = 0
          while gsl_72_ej < gsl_72_es
            set gsl_72_out to push(gsl_72_out, gsl_72_buf[gsl_72_eb + gsl_72_ej])
            set gsl_72_ej to gsl_72_ej + 1
          end
        end
      end
    end
    let gsl_72_out_text = bytes.text(gsl_72_out)
    give trim_text_chars(gsl_72_out_text, gsl_72_lim)
  end

  to is_regional_indicator_codepoint(gsl_72rb_cp)
    if gsl_72rb_cp >= 127462 and gsl_72rb_cp <= 127487 then
      give yes
    end
    give no
  end

  to scan_escape_terminated(gsl_72se_s, gsl_72se_start, gsl_72se_limit, gsl_72se_bel)
    let gsl_72se_i = gsl_72se_start
    while gsl_72se_i < gsl_72se_limit
      let gsl_72se_c = codepoint_from_char(text.slice(gsl_72se_s, gsl_72se_i, 1))
      if gsl_72se_bel and gsl_72se_c == 7 then
        give {stop: gsl_72se_i + 1, complete: yes}
      end
      if gsl_72se_c == 156 then
        give {stop: gsl_72se_i + 1, complete: yes}
      end
      if gsl_72se_c == 27 then
        if gsl_72se_i + 1 >= gsl_72se_limit then
          give {stop: gsl_72se_limit, complete: no}
        end
        if codepoint_from_char(text.slice(gsl_72se_s, gsl_72se_i + 1, 1)) == 92 then
          give {stop: gsl_72se_i + 2, complete: yes}
        end
      end
      set gsl_72se_i to gsl_72se_i + 1
    end
    give {stop: gsl_72se_limit, complete: no}
  end

  to escape_skip_to(gsl_72e_s, gsl_72e_start, gsl_72e_limit)
    let gsl_72e_i = gsl_72e_start + 1
    if gsl_72e_i >= gsl_72e_limit then
      give {stop: gsl_72e_limit, complete: no}
    end
    let gsl_72e_c0 = codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_start, 1))
    let gsl_72e_c1 = codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_i, 1))
    if gsl_72e_c0 == 27 then
      if gsl_72e_c1 == 91 then
        set gsl_72e_i to gsl_72e_i + 1
        while gsl_72e_i < gsl_72e_limit and codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_i, 1)) >= 32 and codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_i, 1)) <= 63
          set gsl_72e_i to gsl_72e_i + 1
        end
        if gsl_72e_i >= gsl_72e_limit then
          give {stop: gsl_72e_limit, complete: no}
        end
        let gsl_72e_f = codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_i, 1))
        if gsl_72e_f >= 64 and gsl_72e_f <= 126 then
          give {stop: gsl_72e_i + 1, complete: yes}
        end
        give {stop: gsl_72e_i, complete: yes}
      end
      if gsl_72e_c1 == 93 then
        give scan_escape_terminated(gsl_72e_s, gsl_72e_i + 1, gsl_72e_limit, yes)
      end
      if gsl_72e_c1 == 80 or gsl_72e_c1 == 88 or gsl_72e_c1 == 94 or gsl_72e_c1 == 95 then
        give scan_escape_terminated(gsl_72e_s, gsl_72e_i + 1, gsl_72e_limit, no)
      end
      let gsl_72e_j = gsl_72e_i
      while gsl_72e_j < gsl_72e_limit and codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_j, 1)) >= 32 and codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_j, 1)) <= 47
        set gsl_72e_j to gsl_72e_j + 1
      end
      if gsl_72e_j >= gsl_72e_limit then
        give {stop: gsl_72e_limit, complete: no}
      end
      let gsl_72e_g = codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_j, 1))
      if gsl_72e_g >= 48 and gsl_72e_g <= 126 then
        give {stop: gsl_72e_j + 1, complete: yes}
      end
      give {stop: gsl_72e_j, complete: yes}
    end
    if gsl_72e_c0 == 155 then
      while gsl_72e_i < gsl_72e_limit and codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_i, 1)) >= 32 and codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_i, 1)) <= 63
        set gsl_72e_i to gsl_72e_i + 1
      end
      if gsl_72e_i >= gsl_72e_limit then
        give {stop: gsl_72e_limit, complete: no}
      end
      let gsl_72e_cf = codepoint_from_char(text.slice(gsl_72e_s, gsl_72e_i, 1))
      if gsl_72e_cf >= 64 and gsl_72e_cf <= 126 then
        give {stop: gsl_72e_i + 1, complete: yes}
      end
      give {stop: gsl_72e_i, complete: yes}
    end
    if gsl_72e_c0 == 157 then
      give scan_escape_terminated(gsl_72e_s, gsl_72e_i, gsl_72e_limit, yes)
    end
    if gsl_72e_c0 == 144 or gsl_72e_c0 == 152 or gsl_72e_c0 == 158 or gsl_72e_c0 == 159 then
      give scan_escape_terminated(gsl_72e_s, gsl_72e_i, gsl_72e_limit, no)
    end
    give {stop: gsl_72e_i, complete: yes}
  end

  to escape_state_at(gsl_72es_s, gsl_72es_pos, gsl_72es_end)
    let gsl_72es_i = gsl_72es_pos
    while gsl_72es_i < gsl_72es_end
      let gsl_72es_c = codepoint_from_char(text.slice(gsl_72es_s, gsl_72es_i, 1))
      if gsl_72es_c == 27 or gsl_72es_c == 155 or gsl_72es_c == 157 or gsl_72es_c == 144 or gsl_72es_c == 152 or gsl_72es_c == 158 or gsl_72es_c == 159 then
        let gsl_72es_skip = escape_skip_to(gsl_72es_s, gsl_72es_i, gsl_72es_end)
        if not gsl_72es_skip.complete then
          give {incomplete: yes, start: gsl_72es_i}
        end
        if gsl_72es_skip.stop <= gsl_72es_i then
          set gsl_72es_i to gsl_72es_i + 1
        else
          set gsl_72es_i to gsl_72es_skip.stop
        end
      else
        set gsl_72es_i to gsl_72es_i + 1
      end
    end
    give {incomplete: no, start: -1}
  end

  to codepoints_from_text(gsl_72cp_t)
    let gsl_72cp_b = bytes.from_text(gsl_72cp_t)
    let gsl_72cp_n = length of gsl_72cp_b
    let gsl_72cp_out = []
    let gsl_72cp_pos = 0
    while gsl_72cp_pos < gsl_72cp_n
      let gsl_72cp_b0 = gsl_72cp_b[gsl_72cp_pos]
      let gsl_72cp_cp = 0
      let gsl_72cp_st = 1
      if gsl_72cp_b0 < 128 then
        set gsl_72cp_cp to gsl_72cp_b0
      else
        if gsl_72cp_b0 < 224 then
          if gsl_72cp_pos + 1 < gsl_72cp_n then
            set gsl_72cp_cp to (gsl_72cp_b0 - 192) * 64 + (gsl_72cp_b[gsl_72cp_pos + 1] - 128)
            set gsl_72cp_st to 2
          end
        else
          if gsl_72cp_b0 < 240 then
            if gsl_72cp_pos + 2 < gsl_72cp_n then
              set gsl_72cp_cp to (gsl_72cp_b0 - 224) * 4096 + (gsl_72cp_b[gsl_72cp_pos + 1] - 128) * 64 + (gsl_72cp_b[gsl_72cp_pos + 2] - 128)
              set gsl_72cp_st to 3
            end
          else
            if gsl_72cp_pos + 3 < gsl_72cp_n then
              set gsl_72cp_cp to (gsl_72cp_b0 - 240) * 262144 + (gsl_72cp_b[gsl_72cp_pos + 1] - 128) * 4096 + (gsl_72cp_b[gsl_72cp_pos + 2] - 128) * 64 + (gsl_72cp_b[gsl_72cp_pos + 3] - 128)
              set gsl_72cp_st to 4
            end
          end
        end
      end
      set gsl_72cp_out to push(gsl_72cp_out, gsl_72cp_cp)
      set gsl_72cp_pos to gsl_72cp_pos + gsl_72cp_st
    end
    give gsl_72cp_out
  end

  to skip_escape_terminated_cps(gsl_72st_cps, gsl_72st_start, gsl_72st_limit, gsl_72st_bel)
    let gsl_72st_i = gsl_72st_start
    while gsl_72st_i < gsl_72st_limit
      let gsl_72st_cp = gsl_72st_cps[gsl_72st_i]
      if gsl_72st_bel and gsl_72st_cp == 7 then
        give {stop: gsl_72st_i + 1, complete: yes}
      end
      if gsl_72st_cp == 156 then
        give {stop: gsl_72st_i + 1, complete: yes}
      end
      if gsl_72st_cp == 27 then
        if gsl_72st_i + 1 >= gsl_72st_limit then
          give {stop: gsl_72st_limit, complete: no}
        end
        if gsl_72st_cps[gsl_72st_i + 1] == 92 then
          give {stop: gsl_72st_i + 2, complete: yes}
        end
      end
      set gsl_72st_i to gsl_72st_i + 1
    end
    give {stop: gsl_72st_limit, complete: no}
  end

  to escape_skip_cps(gsl_72ec_cps, gsl_72ec_start, gsl_72ec_limit)
    let gsl_72ec_i = gsl_72ec_start + 1
    if gsl_72ec_i >= gsl_72ec_limit then
      give {stop: gsl_72ec_limit, complete: no}
    end
    let gsl_72ec_c0 = gsl_72ec_cps[gsl_72ec_start]
    let gsl_72ec_c1 = gsl_72ec_cps[gsl_72ec_i]
    if gsl_72ec_c0 == 27 then
      if gsl_72ec_c1 == 91 then
        set gsl_72ec_i to gsl_72ec_i + 1
        while gsl_72ec_i < gsl_72ec_limit and gsl_72ec_cps[gsl_72ec_i] >= 32 and gsl_72ec_cps[gsl_72ec_i] <= 63
          set gsl_72ec_i to gsl_72ec_i + 1
        end
        if gsl_72ec_i >= gsl_72ec_limit then
          give {stop: gsl_72ec_limit, complete: no}
        end
        let gsl_72ec_f = gsl_72ec_cps[gsl_72ec_i]
        if gsl_72ec_f >= 64 and gsl_72ec_f <= 126 then
          give {stop: gsl_72ec_i + 1, complete: yes}
        end
        give {stop: gsl_72ec_i, complete: yes}
      end
      if gsl_72ec_c1 == 93 then
        give skip_escape_terminated_cps(gsl_72ec_cps, gsl_72ec_i + 1, gsl_72ec_limit, yes)
      end
      if gsl_72ec_c1 == 80 or gsl_72ec_c1 == 88 or gsl_72ec_c1 == 94 or gsl_72ec_c1 == 95 then
        give skip_escape_terminated_cps(gsl_72ec_cps, gsl_72ec_i + 1, gsl_72ec_limit, no)
      end
      let gsl_72ec_j = gsl_72ec_i
      while gsl_72ec_j < gsl_72ec_limit and gsl_72ec_cps[gsl_72ec_j] >= 32 and gsl_72ec_cps[gsl_72ec_j] <= 47
        set gsl_72ec_j to gsl_72ec_j + 1
      end
      if gsl_72ec_j >= gsl_72ec_limit then
        give {stop: gsl_72ec_limit, complete: no}
      end
      let gsl_72ec_g = gsl_72ec_cps[gsl_72ec_j]
      if gsl_72ec_g >= 48 and gsl_72ec_g <= 126 then
        give {stop: gsl_72ec_j + 1, complete: yes}
      end
      give {stop: gsl_72ec_j, complete: yes}
    end
    if gsl_72ec_c0 == 155 then
      while gsl_72ec_i < gsl_72ec_limit and gsl_72ec_cps[gsl_72ec_i] >= 32 and gsl_72ec_cps[gsl_72ec_i] <= 63
        set gsl_72ec_i to gsl_72ec_i + 1
      end
      if gsl_72ec_i >= gsl_72ec_limit then
        give {stop: gsl_72ec_limit, complete: no}
      end
      let gsl_72ec_cf = gsl_72ec_cps[gsl_72ec_i]
      if gsl_72ec_cf >= 64 and gsl_72ec_cf <= 126 then
        give {stop: gsl_72ec_i + 1, complete: yes}
      end
      give {stop: gsl_72ec_i, complete: yes}
    end
    if gsl_72ec_c0 == 157 then
      give skip_escape_terminated_cps(gsl_72ec_cps, gsl_72ec_i, gsl_72ec_limit, yes)
    end
    if gsl_72ec_c0 == 144 or gsl_72ec_c0 == 152 or gsl_72ec_c0 == 158 or gsl_72ec_c0 == 159 then
      give skip_escape_terminated_cps(gsl_72ec_cps, gsl_72ec_i, gsl_72ec_limit, no)
    end
    give {stop: gsl_72ec_i, complete: yes}
  end

  to escape_state_cps(gsl_72es_cps, gsl_72es_pos, gsl_72es_end)
    let gsl_72es_i = gsl_72es_pos
    while gsl_72es_i < gsl_72es_end
      let gsl_72es_c = gsl_72es_cps[gsl_72es_i]
      if gsl_72es_c == 27 or gsl_72es_c == 155 or gsl_72es_c == 157 or gsl_72es_c == 144 or gsl_72es_c == 152 or gsl_72es_c == 158 or gsl_72es_c == 159 then
        let gsl_72es_skip = escape_skip_cps(gsl_72es_cps, gsl_72es_i, gsl_72es_end)
        if not gsl_72es_skip.complete then
          give {incomplete: yes, start: gsl_72es_i}
        end
        if gsl_72es_skip.stop <= gsl_72es_i then
          set gsl_72es_i to gsl_72es_i + 1
        else
          set gsl_72es_i to gsl_72es_skip.stop
        end
      else
        set gsl_72es_i to gsl_72es_i + 1
      end
    end
    give {incomplete: no, start: -1}
  end

  to safe_chunk_take(gsl_72t_s, gsl_72t_pos, gsl_72t_take, gsl_72t_total)
    // Fast path: scan chunk bytes without materializing every codepoint.
    // Fall back to the codepoint scanner only when escape/ZWJ handling is
    // needed at or near the boundary.
    if gsl_72t_pos + gsl_72t_take >= gsl_72t_total then
      give {take: gsl_72t_take, drop_rest: no}
    end
    let gsl_72t_win = text.slice(gsl_72t_s, gsl_72t_pos, gsl_72t_take + 1)
    let gsl_72t_b = bytes.from_text(gsl_72t_win)
    let gsl_72t_bn = length of gsl_72t_b
    let gsl_72t_bi = 0
    let gsl_72t_ci = 0
    let gsl_72t_run = 0
    let gsl_72t_prev_ri = no
    let gsl_72t_next_ri = no
    let gsl_72t_prev_zwj = no
    let gsl_72t_next_zwj = no
    let gsl_72t_prev_ri_run = 0
    let gsl_72t_fallback = no
    while gsl_72t_ci <= gsl_72t_take and gsl_72t_bi < gsl_72t_bn
      let gsl_72t_b0 = gsl_72t_b[gsl_72t_bi]
      let gsl_72t_st = 1
      let gsl_72t_is_ri = no
      let gsl_72t_is_zwj = no
      let gsl_72t_is_intro = no
      let gsl_72t_escaped = no
      if gsl_72t_b0 == 27 then
        let gsl_72t_esc = ascii_escape_skip_bytes(gsl_72t_b, gsl_72t_bn, gsl_72t_bi)
        if not gsl_72t_esc.ascii then
          set gsl_72t_fallback to yes
          break
        end
        if not gsl_72t_esc.complete then
          if gsl_72t_ci > 0 then
            // Complete the escape on the next chunk instead of splitting it.
            give {take: gsl_72t_ci, drop_rest: no}
          end
          // Escape starts at the chunk boundary: allow bounded extension so
          // complete sequences are skipped and overlong ones drop the stream.
          let gsl_72t_cap = max_sanitize_chars_value() * 2
          if gsl_72t_total - gsl_72t_pos < gsl_72t_cap then
            set gsl_72t_cap to gsl_72t_total - gsl_72t_pos
          end
          let gsl_72t_ext_s = text.slice(gsl_72t_s, gsl_72t_pos, gsl_72t_cap)
          let gsl_72t_ext_b = bytes.from_text(gsl_72t_ext_s)
          let gsl_72t_ext_esc = ascii_escape_skip_bytes(gsl_72t_ext_b, length of gsl_72t_ext_b, 0)
          if not gsl_72t_ext_esc.ascii then
            set gsl_72t_fallback to yes
            break
          end
          if not gsl_72t_ext_esc.complete then
            give {take: 0, drop_rest: yes}
          end
          give {take: gsl_72t_ext_esc.stop, drop_rest: no}
        end
        let gsl_72t_eskip = gsl_72t_esc.stop - gsl_72t_bi
        if gsl_72t_ci + gsl_72t_eskip >= gsl_72t_take - 1 then
          set gsl_72t_fallback to yes
          break
        end
        set gsl_72t_ci to gsl_72t_ci + gsl_72t_eskip
        set gsl_72t_bi to gsl_72t_esc.stop
        set gsl_72t_escaped to yes
      end
      if gsl_72t_escaped then
        // Skip the regular per-character update; escape bytes are not text.
      else
      if gsl_72t_b0 < 128 then
        // ESC was handled above.
      else
        if gsl_72t_b0 < 194 then
          set gsl_72t_fallback to yes
          break
        end
        if gsl_72t_b0 < 224 then
          set gsl_72t_st to 2
          if gsl_72t_b0 == 194 and gsl_72t_bi + 1 < gsl_72t_bn then
            let gsl_72t_b1 = gsl_72t_b[gsl_72t_bi + 1]
            if gsl_72t_b1 == 155 or gsl_72t_b1 == 157 or gsl_72t_b1 == 144 or gsl_72t_b1 == 152 or gsl_72t_b1 == 158 or gsl_72t_b1 == 159 then
              set gsl_72t_is_intro to yes
            end
          end
        else
          if gsl_72t_b0 < 240 then
            set gsl_72t_st to 3
            if gsl_72t_b0 == 226 and gsl_72t_bi + 2 < gsl_72t_bn then
              if gsl_72t_b[gsl_72t_bi + 1] == 128 and gsl_72t_b[gsl_72t_bi + 2] == 141 then
                set gsl_72t_is_zwj to yes
              end
            end
          else
            if gsl_72t_b0 <= 244 then
              set gsl_72t_st to 4
              if gsl_72t_b0 == 240 and gsl_72t_bi + 3 < gsl_72t_bn then
                if gsl_72t_b[gsl_72t_bi + 1] == 159 and gsl_72t_b[gsl_72t_bi + 2] == 135 and gsl_72t_b[gsl_72t_bi + 3] >= 166 and gsl_72t_b[gsl_72t_bi + 3] <= 191 then
                  set gsl_72t_is_ri to yes
                end
              end
            else
              set gsl_72t_fallback to yes
              break
            end
          end
        end
      end
      if gsl_72t_is_intro then
        set gsl_72t_fallback to yes
        break
      end
      if gsl_72t_is_ri then
        set gsl_72t_run to gsl_72t_run + 1
      else
        set gsl_72t_run to 0
      end
      if gsl_72t_ci == gsl_72t_take - 1 then
        set gsl_72t_prev_ri to gsl_72t_is_ri
        set gsl_72t_prev_zwj to gsl_72t_is_zwj
        set gsl_72t_prev_ri_run to gsl_72t_run
      end
      if gsl_72t_ci == gsl_72t_take then
        set gsl_72t_next_ri to gsl_72t_is_ri
        set gsl_72t_next_zwj to gsl_72t_is_zwj
      end
      set gsl_72t_bi to gsl_72t_bi + gsl_72t_st
      set gsl_72t_ci to gsl_72t_ci + 1
      end
    end
    if not gsl_72t_fallback and gsl_72t_ci == gsl_72t_take + 1 then
      if gsl_72t_prev_zwj or gsl_72t_next_zwj then
        set gsl_72t_fallback to yes
      else
        if gsl_72t_prev_ri and gsl_72t_next_ri then
          if gsl_72t_prev_ri_run % 2 == 1 then
            give {take: gsl_72t_take - 1, drop_rest: no}
          end
          give {take: gsl_72t_take, drop_rest: no}
        end
        give {take: gsl_72t_take, drop_rest: no}
      end
    end
    give safe_chunk_take_cps(gsl_72t_s, gsl_72t_pos, gsl_72t_take, gsl_72t_total)
  end

  to safe_chunk_take_cps(gsl_72t_s, gsl_72t_pos, gsl_72t_take, gsl_72t_total)
    // Choose a chunk boundary that never splits an escape sequence or a
    // joined grapheme cluster, with bounded linear scanning per chunk.
    if gsl_72t_pos + gsl_72t_take >= gsl_72t_total then
      give {take: gsl_72t_take, drop_rest: no}
    end
    let gsl_72t_win = text.slice(gsl_72t_s, gsl_72t_pos, gsl_72t_take + 1)
    let gsl_72t_cps = codepoints_from_text(gsl_72t_win)
    let gsl_72t_n = length of gsl_72t_cps
    if gsl_72t_n <= gsl_72t_take then
      give {take: gsl_72t_take, drop_rest: no}
    end
    let gsl_72t_end = gsl_72t_take
    let gsl_72t_esc = escape_state_cps(gsl_72t_cps, 0, gsl_72t_end)
    if gsl_72t_esc.incomplete then
      if gsl_72t_esc.start == 0 then
        let gsl_72t_cap = max_sanitize_chars_value() * 2
        let gsl_72t_cap_len = gsl_72t_cap
        if gsl_72t_pos + gsl_72t_cap_len > gsl_72t_total then
          set gsl_72t_cap_len to gsl_72t_total - gsl_72t_pos
        end
        let gsl_72t_ext = codepoints_from_text(text.slice(gsl_72t_s, gsl_72t_pos, gsl_72t_cap_len))
        let gsl_72t_skip = escape_skip_cps(gsl_72t_ext, 0, length of gsl_72t_ext)
        if not gsl_72t_skip.complete then
          // Overlong/unterminated escape: drop the remaining stream rather
          // than materializing or leaking its payload.
          give {take: 0, drop_rest: yes}
        end
        give {take: gsl_72t_skip.stop, drop_rest: no}
      end
      set gsl_72t_end to gsl_72t_esc.start
    end
    if gsl_72t_end <= 0 then
      give {take: 0, drop_rest: yes}
    end
    let gsl_72t_prev = gsl_72t_cps[gsl_72t_end - 1]
    let gsl_72t_next = gsl_72t_cps[gsl_72t_end]
    if is_regional_indicator_codepoint(gsl_72t_prev) and is_regional_indicator_codepoint(gsl_72t_next) then
      let gsl_72t_ri = 0
      let gsl_72t_rip = gsl_72t_end - 1
      while gsl_72t_rip >= 0 and is_regional_indicator_codepoint(gsl_72t_cps[gsl_72t_rip])
        set gsl_72t_ri to gsl_72t_ri + 1
        set gsl_72t_rip to gsl_72t_rip - 1
      end
      if gsl_72t_ri % 2 == 1 then
        set gsl_72t_end to gsl_72t_end - 1
      end
    else
      while gsl_72t_end > 0
        let gsl_72t_prev_cp = gsl_72t_cps[gsl_72t_end - 1]
        let gsl_72t_next_cp = gsl_72t_cps[gsl_72t_end]
        let gsl_72t_bad = no
        if gsl_72t_next_cp == 8205 or gsl_72t_prev_cp == 8205 then
          set gsl_72t_bad to yes
        end
        if gsl_72t_prev_cp == 27 or gsl_72t_prev_cp == 155 or gsl_72t_prev_cp == 157 or gsl_72t_prev_cp == 144 or gsl_72t_prev_cp == 152 or gsl_72t_prev_cp == 158 or gsl_72t_prev_cp == 159 then
          set gsl_72t_bad to yes
        end
        if not gsl_72t_bad then
          break
        end
        set gsl_72t_end to gsl_72t_end - 1
      end
    end
    if gsl_72t_end <= 0 then
      give {take: 0, drop_rest: yes}
    end
    give {take: gsl_72t_end, drop_rest: no}
  end

  to trim_stream_leading_marks(gsl_72m_s, gsl_72m_allowed)
    let gsl_72m_n = length of gsl_72m_s
    if gsl_72m_n == 0 then
      give gsl_72m_s
    end
    let gsl_72m_first = codepoint_from_char(text.slice(gsl_72m_s, 0, 1))
    if not (is_cluster_mark_codepoint(gsl_72m_first)) then
      give gsl_72m_s
    end
    let gsl_72m_j = 0
    let gsl_72m_kept = 0
    let gsl_72m_keep_end = 0
    while gsl_72m_j < gsl_72m_n
      let gsl_72m_cp = codepoint_from_char(text.slice(gsl_72m_s, gsl_72m_j, 1))
      if not (is_cluster_mark_codepoint(gsl_72m_cp)) then
        break
      end
      set gsl_72m_kept to gsl_72m_kept + 1
      if gsl_72m_kept <= gsl_72m_allowed then
        set gsl_72m_keep_end to gsl_72m_j + 1
      end
      set gsl_72m_j to gsl_72m_j + 1
    end
    if gsl_72m_kept <= gsl_72m_allowed then
      give gsl_72m_s
    end
    let gsl_72m_out = ""
    if gsl_72m_keep_end > 0 then
      set gsl_72m_out to text.slice(gsl_72m_s, 0, gsl_72m_keep_end)
    end
    if gsl_72m_j < gsl_72m_n then
      set gsl_72m_out to gsl_72m_out + text.slice(gsl_72m_s, gsl_72m_j, gsl_72m_n - gsl_72m_j)
    end
    give gsl_72m_out
  end

  to trailing_mark_state(gsl_72n_s)
    // Returns {all_marks, trailing}: whether the string consists only of
    // cluster marks and how many marks trail at its end.
    let gsl_72n_n = length of gsl_72n_s
    if gsl_72n_n == 0 then
      give {all_marks: no, trailing: 0}
    end
    if not (is_cluster_mark_codepoint(codepoint_from_char(text.slice(gsl_72n_s, gsl_72n_n - 1, 1)))) then
      give {all_marks: no, trailing: 0}
    end
    let gsl_72n_count = 0
    let gsl_72n_i = gsl_72n_n
    while gsl_72n_i > 0
      let gsl_72n_cp = codepoint_from_char(text.slice(gsl_72n_s, gsl_72n_i - 1, 1))
      if not (is_cluster_mark_codepoint(gsl_72n_cp)) then
        give {all_marks: no, trailing: gsl_72n_count}
      end
      set gsl_72n_count to gsl_72n_count + 1
      set gsl_72n_i to gsl_72n_i - 1
    end
    give {all_marks: yes, trailing: gsl_72n_count}
  end

  to is_droppable_leading_char(gsl_72w_s)
    if not (is_text(gsl_72w_s)) then
      give no
    end
    if length of gsl_72w_s == 0 then
      give no
    end
    let gsl_72w_b = bytes.from_text(text.slice(gsl_72w_s, 0, 1))
    let gsl_72w_st = utf8_char_step(gsl_72w_b, length of gsl_72w_b, 0)
    if gsl_72w_st <= 0 then
      give no
    end
    let gsl_72w_cp = codepoint_from_bytes(gsl_72w_b, 0, gsl_72w_st)
    if not (is_forbidden_codepoint(gsl_72w_cp)) then
      give no
    end
    if gsl_72w_cp == 27 or gsl_72w_cp == 155 or gsl_72w_cp == 157 or gsl_72w_cp == 144 or gsl_72w_cp == 152 or gsl_72w_cp == 158 or gsl_72w_cp == 159 then
      give no
    end
    if gsl_72w_cp == 9 or gsl_72w_cp == 10 or gsl_72w_cp == 13 or gsl_72w_cp == 133 or gsl_72w_cp == 8232 or gsl_72w_cp == 8233 then
      give no
    end
    give yes
  end

  to strip_forbidden_chunk_prefix(gsl_72w_chunk, gsl_72w_pattern)
    if not (is_droppable_leading_char(gsl_72w_chunk)) then
      give gsl_72w_chunk
    end
    // Caller bounds chunk to max_sanitize_chars_value() so regex never sees
    // attacker-sized input. A regex engine error degrades to the slow path.
    try
      give regex.replace(gsl_72w_chunk, gsl_72w_pattern, "")
    catch gsl_72w_err
      give gsl_72w_chunk
    end
  end

  to sanitize_limited(gsl_72w_value, gsl_72w_limit)
    let gsl_72w_lim = clamp_whole(gsl_72w_limit, 0, 0, max_label_chars_value())
    if gsl_72w_lim <= 0 then
      give ""
    end
    if not (is_text(gsl_72w_value)) then
      try
        give sanitize_limited_once(gsl_72w_value, gsl_72w_lim)
      catch gsl_72w_err
        give ""
      end
    end
    let gsl_72w_total = length of gsl_72w_value
    if gsl_72w_total == 0 then
      give ""
    end
    let gsl_72w_chunk = max_sanitize_chars_value()
    if gsl_72w_total <= gsl_72w_chunk then
      try
        give sanitize_limited_once(gsl_72w_value, gsl_72w_lim)
      catch gsl_72w_err
        give ""
      end
    end
    // If the full input fits within the output budget, sanitize it in one pass
    // so grapheme clusters are never split across chunk boundaries.
    if gsl_72w_total <= gsl_72w_lim then
      try
        give sanitize_limited_once(gsl_72w_value, gsl_72w_lim)
      catch gsl_72w_err
        give ""
      end
    end
    // Stream the entire input in bounded chunks. Leading forbidden runs are
    // skipped a bounded chunk at a time with a guarded regex; there is no
    // fixed total scan cutoff that could silently discard trailing text.
    let gsl_72w_out = ""
    let gsl_72w_pos = 0
    let gsl_72w_carry_marks = 0
    let gsl_72w_pattern = "\\A[" + forbidden_prefix_class_text() + "]+"
    while gsl_72w_pos < gsl_72w_total and length of gsl_72w_out < gsl_72w_lim
      let gsl_72w_take = gsl_72w_total - gsl_72w_pos
      if gsl_72w_take > gsl_72w_chunk then
        set gsl_72w_take to gsl_72w_chunk
      end
      if is_droppable_leading_char(text.slice(gsl_72w_value, gsl_72w_pos, 1)) then
        let gsl_72w_probe = text.slice(gsl_72w_value, gsl_72w_pos, gsl_72w_take)
        let gsl_72w_stripped_probe = strip_forbidden_chunk_prefix(gsl_72w_probe, gsl_72w_pattern)
        let gsl_72w_dropped = gsl_72w_take - length of gsl_72w_stripped_probe
        if gsl_72w_dropped > 0 then
          set gsl_72w_pos to gsl_72w_pos + gsl_72w_dropped
        else
          // Regex unavailable/failed: fall through to the bounded slow path.
          let gsl_72w_plan = safe_chunk_take(gsl_72w_value, gsl_72w_pos, gsl_72w_take, gsl_72w_total)
          if gsl_72w_plan.drop_rest then
            break
          end
          set gsl_72w_take to gsl_72w_plan.take
          if gsl_72w_take <= 0 then
            break
          end
          let gsl_72w_piece2 = text.slice(gsl_72w_value, gsl_72w_pos, gsl_72w_take)
          let gsl_72w_clean2 = ""
          try
            set gsl_72w_clean2 to sanitize_limited_once(gsl_72w_piece2, gsl_72w_lim)
          catch gsl_72w_err
            set gsl_72w_clean2 to ""
          end
          if length of gsl_72w_clean2 > 0 then
            let gsl_72w_room2 = gsl_72w_lim - length of gsl_72w_out
            if length of gsl_72w_clean2 > gsl_72w_room2 then
              set gsl_72w_clean2 to trim_text_chars(gsl_72w_clean2, gsl_72w_room2)
            end
            if length of gsl_72w_clean2 > 0 then
              let gsl_72w_marks2 = trailing_mark_state(gsl_72w_clean2)
              if gsl_72w_marks2.all_marks then
                set gsl_72w_carry_marks to gsl_72w_carry_marks + gsl_72w_marks2.trailing
              else
                set gsl_72w_carry_marks to gsl_72w_marks2.trailing
              end
            end
            set gsl_72w_out to gsl_72w_out + gsl_72w_clean2
          end
          set gsl_72w_pos to gsl_72w_pos + gsl_72w_take
        end
      else
        let gsl_72w_plan = safe_chunk_take(gsl_72w_value, gsl_72w_pos, gsl_72w_take, gsl_72w_total)
        if gsl_72w_plan.drop_rest then
          break
        end
        set gsl_72w_take to gsl_72w_plan.take
        if gsl_72w_take <= 0 then
          break
        end
        let gsl_72w_piece = text.slice(gsl_72w_value, gsl_72w_pos, gsl_72w_take)
        let gsl_72w_allow = max_combining_marks_value() - gsl_72w_carry_marks
        if gsl_72w_allow < 0 then
          set gsl_72w_allow to 0
        end
        set gsl_72w_piece to trim_stream_leading_marks(gsl_72w_piece, gsl_72w_allow)
        let gsl_72w_clean = ""
        try
          set gsl_72w_clean to sanitize_limited_once(gsl_72w_piece, gsl_72w_lim)
        catch gsl_72w_err
          set gsl_72w_clean to ""
        end
        if length of gsl_72w_clean > 0 then
          let gsl_72w_room = gsl_72w_lim - length of gsl_72w_out
          if length of gsl_72w_clean > gsl_72w_room then
            set gsl_72w_clean to trim_text_chars(gsl_72w_clean, gsl_72w_room)
          end
          if length of gsl_72w_clean > 0 then
            let gsl_72w_marks = trailing_mark_state(gsl_72w_clean)
            if gsl_72w_marks.all_marks then
              set gsl_72w_carry_marks to gsl_72w_carry_marks + gsl_72w_marks.trailing
            else
              set gsl_72w_carry_marks to gsl_72w_marks.trailing
            end
          end
          set gsl_72w_out to gsl_72w_out + gsl_72w_clean
        end
        set gsl_72w_pos to gsl_72w_pos + gsl_72w_take
      end
    end
    give gsl_72w_out
  end

  public to sanitize_line(gsl_72_in)
    give sanitize_limited(gsl_72_in, max_sanitize_chars_value())
  end

  public to clean_utf8_bytes(gsl_70c_b)
    let gsl_70c_repaired = clean_utf8_bytes_limited(gsl_70c_b, max_sanitize_chars_value())
    // Exported display-safe helper: repairing UTF-8 validity alone would
    // still allow ESC/C1/OSC and bidi/control injection through to terminals.
    give sanitize_line(gsl_70c_repaired)
  end

  public to safe_text(value)
    give sanitize_limited(value, max_sanitize_chars_value())
  end

  public to spaces(gsl_43_in)
    let gsl_43_n = clamp_whole(gsl_43_in, 0, 0, max_text_width_value())
    let gsl_43_out = ""
    let gsl_43_chunk = " "
    let gsl_43_remaining = gsl_43_n
    while gsl_43_remaining > 0
      if gsl_43_remaining % 2 == 1 then
        set gsl_43_out to gsl_43_out + gsl_43_chunk
      end
      set gsl_43_remaining to floor(gsl_43_remaining / 2)
      if gsl_43_remaining > 0 then
        set gsl_43_chunk to gsl_43_chunk + gsl_43_chunk
      end
    end
    give gsl_43_out
  end

  to is_zero_width_codepoint(gsl_73z_cp)
    if gsl_73z_cp < 43014 then
      if gsl_73z_cp < 3633 then
        if gsl_73z_cp < 2620 then
          if gsl_73z_cp < 2027 then
            if gsl_73z_cp < 1552 then
              if gsl_73z_cp < 1425 then
                if gsl_73z_cp < 173 then
                  if gsl_73z_cp < 127 then
                    if gsl_73z_cp >= 0 and gsl_73z_cp <= 31 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 159 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 173 then
                    give yes
                  end
                  if gsl_73z_cp < 1155 then
                    if gsl_73z_cp >= 768 and gsl_73z_cp <= 879 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 1161 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 1469 then
                  give yes
                end
                if gsl_73z_cp < 1476 then
                  if gsl_73z_cp < 1473 then
                    if gsl_73z_cp == 1471 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 1474 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 1477 then
                    give yes
                  end
                  if gsl_73z_cp < 1536 then
                    if gsl_73z_cp == 1479 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 1541 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 1562 then
                give yes
              end
              if gsl_73z_cp < 1767 then
                if gsl_73z_cp < 1648 then
                  if gsl_73z_cp < 1611 then
                    if gsl_73z_cp == 1564 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 1631 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 1648 then
                    give yes
                  end
                  if gsl_73z_cp < 1759 then
                    if gsl_73z_cp >= 1750 and gsl_73z_cp <= 1757 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 1764 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 1768 then
                  give yes
                end
                if gsl_73z_cp < 1809 then
                  if gsl_73z_cp < 1807 then
                    if gsl_73z_cp >= 1770 and gsl_73z_cp <= 1773 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 1807 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 1809 then
                    give yes
                  end
                  if gsl_73z_cp < 1958 then
                    if gsl_73z_cp >= 1840 and gsl_73z_cp <= 1866 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 1968 then
                      give yes
                    end
                    give no
                  end
                end
              end
            end
          else
            if gsl_73z_cp <= 2035 then
              give yes
            end
            if gsl_73z_cp < 2369 then
              if gsl_73z_cp < 2137 then
                if gsl_73z_cp < 2075 then
                  if gsl_73z_cp < 2070 then
                    if gsl_73z_cp == 2045 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2073 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 2083 then
                    give yes
                  end
                  if gsl_73z_cp < 2089 then
                    if gsl_73z_cp >= 2085 and gsl_73z_cp <= 2087 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2093 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 2139 then
                  give yes
                end
                if gsl_73z_cp < 2250 then
                  if gsl_73z_cp < 2199 then
                    if gsl_73z_cp >= 2192 and gsl_73z_cp <= 2193 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2207 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 2306 then
                    give yes
                  end
                  if gsl_73z_cp < 2364 then
                    if gsl_73z_cp == 2362 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2364 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 2376 then
                give yes
              end
              if gsl_73z_cp < 2497 then
                if gsl_73z_cp < 2402 then
                  if gsl_73z_cp < 2385 then
                    if gsl_73z_cp == 2381 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2391 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 2403 then
                    give yes
                  end
                  if gsl_73z_cp < 2492 then
                    if gsl_73z_cp == 2433 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2492 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 2500 then
                  give yes
                end
                if gsl_73z_cp < 2558 then
                  if gsl_73z_cp < 2530 then
                    if gsl_73z_cp == 2509 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2531 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 2558 then
                    give yes
                  end
                  if gsl_73z_cp >= 2561 and gsl_73z_cp <= 2562 then
                    give yes
                  end
                  give no
                end
              end
            end
          end
        else
          if gsl_73z_cp <= 2620 then
            give yes
          end
          if gsl_73z_cp < 3072 then
            if gsl_73z_cp < 2786 then
              if gsl_73z_cp < 2677 then
                if gsl_73z_cp < 2635 then
                  if gsl_73z_cp < 2631 then
                    if gsl_73z_cp >= 2625 and gsl_73z_cp <= 2626 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2632 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 2637 then
                    give yes
                  end
                  if gsl_73z_cp < 2672 then
                    if gsl_73z_cp == 2641 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2673 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 2677 then
                  give yes
                end
                if gsl_73z_cp < 2753 then
                  if gsl_73z_cp < 2748 then
                    if gsl_73z_cp >= 2689 and gsl_73z_cp <= 2690 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2748 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 2757 then
                    give yes
                  end
                  if gsl_73z_cp < 2765 then
                    if gsl_73z_cp >= 2759 and gsl_73z_cp <= 2760 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2765 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 2787 then
                give yes
              end
              if gsl_73z_cp < 2893 then
                if gsl_73z_cp < 2876 then
                  if gsl_73z_cp < 2817 then
                    if gsl_73z_cp >= 2810 and gsl_73z_cp <= 2815 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2817 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 2876 then
                    give yes
                  end
                  if gsl_73z_cp < 2881 then
                    if gsl_73z_cp == 2879 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2884 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 2893 then
                  give yes
                end
                if gsl_73z_cp < 2946 then
                  if gsl_73z_cp < 2914 then
                    if gsl_73z_cp >= 2901 and gsl_73z_cp <= 2902 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 2915 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 2946 then
                    give yes
                  end
                  if gsl_73z_cp < 3021 then
                    if gsl_73z_cp == 3008 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3021 then
                      give yes
                    end
                    give no
                  end
                end
              end
            end
          else
            if gsl_73z_cp <= 3072 then
              give yes
            end
            if gsl_73z_cp < 3276 then
              if gsl_73z_cp < 3157 then
                if gsl_73z_cp < 3134 then
                  if gsl_73z_cp < 3132 then
                    if gsl_73z_cp == 3076 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3132 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 3136 then
                    give yes
                  end
                  if gsl_73z_cp < 3146 then
                    if gsl_73z_cp >= 3142 and gsl_73z_cp <= 3144 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3149 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 3158 then
                  give yes
                end
                if gsl_73z_cp < 3260 then
                  if gsl_73z_cp < 3201 then
                    if gsl_73z_cp >= 3170 and gsl_73z_cp <= 3171 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3201 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 3260 then
                    give yes
                  end
                  if gsl_73z_cp < 3270 then
                    if gsl_73z_cp == 3263 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3270 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 3277 then
                give yes
              end
              if gsl_73z_cp < 3426 then
                if gsl_73z_cp < 3387 then
                  if gsl_73z_cp < 3328 then
                    if gsl_73z_cp >= 3298 and gsl_73z_cp <= 3299 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3329 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 3388 then
                    give yes
                  end
                  if gsl_73z_cp < 3405 then
                    if gsl_73z_cp >= 3393 and gsl_73z_cp <= 3396 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3405 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 3427 then
                  give yes
                end
                if gsl_73z_cp < 3538 then
                  if gsl_73z_cp < 3530 then
                    if gsl_73z_cp == 3457 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3530 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 3540 then
                    give yes
                  end
                  if gsl_73z_cp == 3542 then
                    give yes
                  end
                  give no
                end
              end
            end
          end
        end
      else
        if gsl_73z_cp <= 3633 then
          give yes
        end
        if gsl_73z_cp < 6742 then
          if gsl_73z_cp < 4229 then
            if gsl_73z_cp < 3974 then
              if gsl_73z_cp < 3864 then
                if gsl_73z_cp < 3761 then
                  if gsl_73z_cp < 3655 then
                    if gsl_73z_cp >= 3636 and gsl_73z_cp <= 3642 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3662 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 3761 then
                    give yes
                  end
                  if gsl_73z_cp < 3784 then
                    if gsl_73z_cp >= 3764 and gsl_73z_cp <= 3772 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3790 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 3865 then
                  give yes
                end
                if gsl_73z_cp < 3897 then
                  if gsl_73z_cp < 3895 then
                    if gsl_73z_cp == 3893 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3895 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 3897 then
                    give yes
                  end
                  if gsl_73z_cp < 3968 then
                    if gsl_73z_cp >= 3953 and gsl_73z_cp <= 3966 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 3972 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 3975 then
                give yes
              end
              if gsl_73z_cp < 4153 then
                if gsl_73z_cp < 4038 then
                  if gsl_73z_cp < 3993 then
                    if gsl_73z_cp >= 3981 and gsl_73z_cp <= 3991 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 4028 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 4038 then
                    give yes
                  end
                  if gsl_73z_cp < 4146 then
                    if gsl_73z_cp >= 4141 and gsl_73z_cp <= 4144 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 4151 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 4154 then
                  give yes
                end
                if gsl_73z_cp < 4190 then
                  if gsl_73z_cp < 4184 then
                    if gsl_73z_cp >= 4157 and gsl_73z_cp <= 4158 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 4185 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 4192 then
                    give yes
                  end
                  if gsl_73z_cp < 4226 then
                    if gsl_73z_cp >= 4209 and gsl_73z_cp <= 4212 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 4226 then
                      give yes
                    end
                    give no
                  end
                end
              end
            end
          else
            if gsl_73z_cp <= 4230 then
              give yes
            end
            if gsl_73z_cp < 6089 then
              if gsl_73z_cp < 5938 then
                if gsl_73z_cp < 4448 then
                  if gsl_73z_cp < 4253 then
                    if gsl_73z_cp == 4237 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 4253 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 4607 then
                    give yes
                  end
                  if gsl_73z_cp < 5906 then
                    if gsl_73z_cp >= 4957 and gsl_73z_cp <= 4959 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 5908 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 5939 then
                  give yes
                end
                if gsl_73z_cp < 6068 then
                  if gsl_73z_cp < 6002 then
                    if gsl_73z_cp >= 5970 and gsl_73z_cp <= 5971 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 6003 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 6069 then
                    give yes
                  end
                  if gsl_73z_cp < 6086 then
                    if gsl_73z_cp >= 6071 and gsl_73z_cp <= 6077 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 6086 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 6099 then
                give yes
              end
              if gsl_73z_cp < 6439 then
                if gsl_73z_cp < 6277 then
                  if gsl_73z_cp < 6155 then
                    if gsl_73z_cp == 6109 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 6159 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 6278 then
                    give yes
                  end
                  if gsl_73z_cp < 6432 then
                    if gsl_73z_cp == 6313 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 6434 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 6440 then
                  give yes
                end
                if gsl_73z_cp < 6679 then
                  if gsl_73z_cp < 6457 then
                    if gsl_73z_cp == 6450 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 6459 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 6680 then
                    give yes
                  end
                  if gsl_73z_cp == 6683 then
                    give yes
                  end
                  give no
                end
              end
            end
          end
        else
          if gsl_73z_cp <= 6742 then
            give yes
          end
          if gsl_73z_cp < 7222 then
            if gsl_73z_cp < 6978 then
              if gsl_73z_cp < 6783 then
                if gsl_73z_cp < 6754 then
                  if gsl_73z_cp < 6752 then
                    if gsl_73z_cp >= 6744 and gsl_73z_cp <= 6750 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 6752 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 6754 then
                    give yes
                  end
                  if gsl_73z_cp < 6771 then
                    if gsl_73z_cp >= 6757 and gsl_73z_cp <= 6764 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 6780 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 6783 then
                  give yes
                end
                if gsl_73z_cp < 6964 then
                  if gsl_73z_cp < 6912 then
                    if gsl_73z_cp >= 6832 and gsl_73z_cp <= 6862 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 6915 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 6964 then
                    give yes
                  end
                  if gsl_73z_cp < 6972 then
                    if gsl_73z_cp >= 6966 and gsl_73z_cp <= 6970 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 6972 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 6978 then
                give yes
              end
              if gsl_73z_cp < 7142 then
                if gsl_73z_cp < 7074 then
                  if gsl_73z_cp < 7040 then
                    if gsl_73z_cp >= 7019 and gsl_73z_cp <= 7027 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 7041 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 7077 then
                    give yes
                  end
                  if gsl_73z_cp < 7083 then
                    if gsl_73z_cp >= 7080 and gsl_73z_cp <= 7081 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 7085 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 7142 then
                  give yes
                end
                if gsl_73z_cp < 7151 then
                  if gsl_73z_cp < 7149 then
                    if gsl_73z_cp >= 7144 and gsl_73z_cp <= 7145 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 7149 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 7153 then
                    give yes
                  end
                  if gsl_73z_cp >= 7212 and gsl_73z_cp <= 7219 then
                    give yes
                  end
                  give no
                end
              end
            end
          else
            if gsl_73z_cp <= 7223 then
              give yes
            end
            if gsl_73z_cp < 8400 then
              if gsl_73z_cp < 7416 then
                if gsl_73z_cp < 7394 then
                  if gsl_73z_cp < 7380 then
                    if gsl_73z_cp >= 7376 and gsl_73z_cp <= 7378 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 7392 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 7400 then
                    give yes
                  end
                  if gsl_73z_cp < 7412 then
                    if gsl_73z_cp == 7405 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 7412 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 7417 then
                  give yes
                end
                if gsl_73z_cp < 8232 then
                  if gsl_73z_cp < 8203 then
                    if gsl_73z_cp >= 7616 and gsl_73z_cp <= 7679 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 8207 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 8238 then
                    give yes
                  end
                  if gsl_73z_cp < 8294 then
                    if gsl_73z_cp >= 8288 and gsl_73z_cp <= 8292 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 8303 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 8432 then
                give yes
              end
              if gsl_73z_cp < 42607 then
                if gsl_73z_cp < 11744 then
                  if gsl_73z_cp < 11647 then
                    if gsl_73z_cp >= 11503 and gsl_73z_cp <= 11505 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 11647 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 11775 then
                    give yes
                  end
                  if gsl_73z_cp < 12441 then
                    if gsl_73z_cp >= 12330 and gsl_73z_cp <= 12333 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 12442 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 42610 then
                  give yes
                end
                if gsl_73z_cp < 42736 then
                  if gsl_73z_cp < 42654 then
                    if gsl_73z_cp >= 42612 and gsl_73z_cp <= 42621 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 42655 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 42737 then
                    give yes
                  end
                  if gsl_73z_cp == 43010 then
                    give yes
                  end
                  give no
                end
              end
            end
          end
        end
      end
    else
      if gsl_73z_cp <= 43014 then
        give yes
      end
      if gsl_73z_cp < 71090 then
        if gsl_73z_cp < 69291 then
          if gsl_73z_cp < 43713 then
            if gsl_73z_cp < 43452 then
              if gsl_73z_cp < 43263 then
                if gsl_73z_cp < 43052 then
                  if gsl_73z_cp < 43045 then
                    if gsl_73z_cp == 43019 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 43046 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 43052 then
                    give yes
                  end
                  if gsl_73z_cp < 43232 then
                    if gsl_73z_cp >= 43204 and gsl_73z_cp <= 43205 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 43249 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 43263 then
                  give yes
                end
                if gsl_73z_cp < 43392 then
                  if gsl_73z_cp < 43335 then
                    if gsl_73z_cp >= 43302 and gsl_73z_cp <= 43309 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 43345 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 43394 then
                    give yes
                  end
                  if gsl_73z_cp < 43446 then
                    if gsl_73z_cp == 43443 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 43449 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 43453 then
                give yes
              end
              if gsl_73z_cp < 43596 then
                if gsl_73z_cp < 43569 then
                  if gsl_73z_cp < 43561 then
                    if gsl_73z_cp == 43493 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 43566 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 43570 then
                    give yes
                  end
                  if gsl_73z_cp < 43587 then
                    if gsl_73z_cp >= 43573 and gsl_73z_cp <= 43574 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 43587 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 43596 then
                  give yes
                end
                if gsl_73z_cp < 43698 then
                  if gsl_73z_cp < 43696 then
                    if gsl_73z_cp == 43644 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 43696 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 43700 then
                    give yes
                  end
                  if gsl_73z_cp < 43710 then
                    if gsl_73z_cp >= 43703 and gsl_73z_cp <= 43704 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 43711 then
                      give yes
                    end
                    give no
                  end
                end
              end
            end
          else
            if gsl_73z_cp <= 43713 then
              give yes
            end
            if gsl_73z_cp < 66045 then
              if gsl_73z_cp < 55216 then
                if gsl_73z_cp < 44005 then
                  if gsl_73z_cp < 43766 then
                    if gsl_73z_cp >= 43756 and gsl_73z_cp <= 43757 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 43766 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 44005 then
                    give yes
                  end
                  if gsl_73z_cp < 44013 then
                    if gsl_73z_cp == 44008 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 44013 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 55295 then
                  give yes
                end
                if gsl_73z_cp < 65056 then
                  if gsl_73z_cp < 65024 then
                    if gsl_73z_cp == 64286 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 65039 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 65071 then
                    give yes
                  end
                  if gsl_73z_cp < 65529 then
                    if gsl_73z_cp == 65279 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 65531 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 66045 then
                give yes
              end
              if gsl_73z_cp < 68152 then
                if gsl_73z_cp < 68097 then
                  if gsl_73z_cp < 66422 then
                    if gsl_73z_cp == 66272 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 66426 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 68099 then
                    give yes
                  end
                  if gsl_73z_cp < 68108 then
                    if gsl_73z_cp >= 68101 and gsl_73z_cp <= 68102 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 68111 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 68154 then
                  give yes
                end
                if gsl_73z_cp < 68900 then
                  if gsl_73z_cp < 68325 then
                    if gsl_73z_cp == 68159 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 68326 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 68903 then
                    give yes
                  end
                  if gsl_73z_cp >= 68969 and gsl_73z_cp <= 68973 then
                    give yes
                  end
                  give no
                end
              end
            end
          end
        else
          if gsl_73z_cp <= 69292 then
            give yes
          end
          if gsl_73z_cp < 70198 then
            if gsl_73z_cp < 69826 then
              if gsl_73z_cp < 69744 then
                if gsl_73z_cp < 69506 then
                  if gsl_73z_cp < 69446 then
                    if gsl_73z_cp >= 69372 and gsl_73z_cp <= 69375 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 69456 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 69509 then
                    give yes
                  end
                  if gsl_73z_cp < 69688 then
                    if gsl_73z_cp == 69633 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 69702 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 69744 then
                  give yes
                end
                if gsl_73z_cp < 69811 then
                  if gsl_73z_cp < 69759 then
                    if gsl_73z_cp >= 69747 and gsl_73z_cp <= 69748 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 69761 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 69814 then
                    give yes
                  end
                  if gsl_73z_cp < 69821 then
                    if gsl_73z_cp >= 69817 and gsl_73z_cp <= 69818 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 69821 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 69826 then
                give yes
              end
              if gsl_73z_cp < 70016 then
                if gsl_73z_cp < 69927 then
                  if gsl_73z_cp < 69888 then
                    if gsl_73z_cp == 69837 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 69890 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 69931 then
                    give yes
                  end
                  if gsl_73z_cp < 70003 then
                    if gsl_73z_cp >= 69933 and gsl_73z_cp <= 69940 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70003 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 70017 then
                  give yes
                end
                if gsl_73z_cp < 70095 then
                  if gsl_73z_cp < 70089 then
                    if gsl_73z_cp >= 70070 and gsl_73z_cp <= 70078 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70092 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 70095 then
                    give yes
                  end
                  if gsl_73z_cp < 70196 then
                    if gsl_73z_cp >= 70191 and gsl_73z_cp <= 70193 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70196 then
                      give yes
                    end
                    give no
                  end
                end
              end
            end
          else
            if gsl_73z_cp <= 70199 then
              give yes
            end
            if gsl_73z_cp < 70608 then
              if gsl_73z_cp < 70459 then
                if gsl_73z_cp < 70367 then
                  if gsl_73z_cp < 70209 then
                    if gsl_73z_cp == 70206 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70209 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 70367 then
                    give yes
                  end
                  if gsl_73z_cp < 70400 then
                    if gsl_73z_cp >= 70371 and gsl_73z_cp <= 70378 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70401 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 70460 then
                  give yes
                end
                if gsl_73z_cp < 70512 then
                  if gsl_73z_cp < 70502 then
                    if gsl_73z_cp == 70464 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70508 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 70516 then
                    give yes
                  end
                  if gsl_73z_cp < 70606 then
                    if gsl_73z_cp >= 70587 and gsl_73z_cp <= 70592 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70606 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 70608 then
                give yes
              end
              if gsl_73z_cp < 70750 then
                if gsl_73z_cp < 70712 then
                  if gsl_73z_cp < 70625 then
                    if gsl_73z_cp == 70610 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70626 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 70719 then
                    give yes
                  end
                  if gsl_73z_cp < 70726 then
                    if gsl_73z_cp >= 70722 and gsl_73z_cp <= 70724 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70726 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 70750 then
                  give yes
                end
                if gsl_73z_cp < 70847 then
                  if gsl_73z_cp < 70842 then
                    if gsl_73z_cp >= 70835 and gsl_73z_cp <= 70840 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 70842 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 70848 then
                    give yes
                  end
                  if gsl_73z_cp >= 70850 and gsl_73z_cp <= 70851 then
                    give yes
                  end
                  give no
                end
              end
            end
          end
        end
      else
        if gsl_73z_cp <= 71093 then
          give yes
        end
        if gsl_73z_cp < 73472 then
          if gsl_73z_cp < 72243 then
            if gsl_73z_cp < 71455 then
              if gsl_73z_cp < 71231 then
                if gsl_73z_cp < 71132 then
                  if gsl_73z_cp < 71103 then
                    if gsl_73z_cp >= 71100 and gsl_73z_cp <= 71101 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 71104 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 71133 then
                    give yes
                  end
                  if gsl_73z_cp < 71229 then
                    if gsl_73z_cp >= 71219 and gsl_73z_cp <= 71226 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 71229 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 71232 then
                  give yes
                end
                if gsl_73z_cp < 71344 then
                  if gsl_73z_cp < 71341 then
                    if gsl_73z_cp == 71339 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 71341 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 71349 then
                    give yes
                  end
                  if gsl_73z_cp < 71453 then
                    if gsl_73z_cp == 71351 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 71453 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 71455 then
                give yes
              end
              if gsl_73z_cp < 71998 then
                if gsl_73z_cp < 71727 then
                  if gsl_73z_cp < 71463 then
                    if gsl_73z_cp >= 71458 and gsl_73z_cp <= 71461 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 71467 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 71735 then
                    give yes
                  end
                  if gsl_73z_cp < 71995 then
                    if gsl_73z_cp >= 71737 and gsl_73z_cp <= 71738 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 71996 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 71998 then
                  give yes
                end
                if gsl_73z_cp < 72154 then
                  if gsl_73z_cp < 72148 then
                    if gsl_73z_cp == 72003 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 72151 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 72155 then
                    give yes
                  end
                  if gsl_73z_cp < 72193 then
                    if gsl_73z_cp == 72160 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 72202 then
                      give yes
                    end
                    give no
                  end
                end
              end
            end
          else
            if gsl_73z_cp <= 72248 then
              give yes
            end
            if gsl_73z_cp < 72882 then
              if gsl_73z_cp < 72344 then
                if gsl_73z_cp < 72273 then
                  if gsl_73z_cp < 72263 then
                    if gsl_73z_cp >= 72251 and gsl_73z_cp <= 72254 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 72263 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 72278 then
                    give yes
                  end
                  if gsl_73z_cp < 72330 then
                    if gsl_73z_cp >= 72281 and gsl_73z_cp <= 72283 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 72342 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 72345 then
                  give yes
                end
                if gsl_73z_cp < 72767 then
                  if gsl_73z_cp < 72760 then
                    if gsl_73z_cp >= 72752 and gsl_73z_cp <= 72758 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 72765 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 72767 then
                    give yes
                  end
                  if gsl_73z_cp < 72874 then
                    if gsl_73z_cp >= 72850 and gsl_73z_cp <= 72871 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 72880 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 72883 then
                give yes
              end
              if gsl_73z_cp < 73031 then
                if gsl_73z_cp < 73018 then
                  if gsl_73z_cp < 73009 then
                    if gsl_73z_cp >= 72885 and gsl_73z_cp <= 72886 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 73014 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 73018 then
                    give yes
                  end
                  if gsl_73z_cp < 73023 then
                    if gsl_73z_cp >= 73020 and gsl_73z_cp <= 73021 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 73029 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 73031 then
                  give yes
                end
                if gsl_73z_cp < 73111 then
                  if gsl_73z_cp < 73109 then
                    if gsl_73z_cp >= 73104 and gsl_73z_cp <= 73105 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 73109 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 73111 then
                    give yes
                  end
                  if gsl_73z_cp >= 73459 and gsl_73z_cp <= 73460 then
                    give yes
                  end
                  give no
                end
              end
            end
          end
        else
          if gsl_73z_cp <= 73473 then
            give yes
          end
          if gsl_73z_cp < 121344 then
            if gsl_73z_cp < 94095 then
              if gsl_73z_cp < 78919 then
                if gsl_73z_cp < 73538 then
                  if gsl_73z_cp < 73536 then
                    if gsl_73z_cp >= 73526 and gsl_73z_cp <= 73530 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 73536 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 73538 then
                    give yes
                  end
                  if gsl_73z_cp < 78896 then
                    if gsl_73z_cp == 73562 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 78912 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 78933 then
                  give yes
                end
                if gsl_73z_cp < 92912 then
                  if gsl_73z_cp < 90413 then
                    if gsl_73z_cp >= 90398 and gsl_73z_cp <= 90409 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 90415 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 92916 then
                    give yes
                  end
                  if gsl_73z_cp < 94031 then
                    if gsl_73z_cp >= 92976 and gsl_73z_cp <= 92982 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 94031 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 94098 then
                give yes
              end
              if gsl_73z_cp < 119143 then
                if gsl_73z_cp < 113824 then
                  if gsl_73z_cp < 113821 then
                    if gsl_73z_cp == 94180 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 113822 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 113827 then
                    give yes
                  end
                  if gsl_73z_cp < 118576 then
                    if gsl_73z_cp >= 118528 and gsl_73z_cp <= 118573 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 118598 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 119145 then
                  give yes
                end
                if gsl_73z_cp < 119210 then
                  if gsl_73z_cp < 119173 then
                    if gsl_73z_cp >= 119155 and gsl_73z_cp <= 119170 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 119179 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 119213 then
                    give yes
                  end
                  if gsl_73z_cp >= 119362 and gsl_73z_cp <= 119364 then
                    give yes
                  end
                  give no
                end
              end
            end
          else
            if gsl_73z_cp <= 121398 then
              give yes
            end
            if gsl_73z_cp < 123184 then
              if gsl_73z_cp < 122880 then
                if gsl_73z_cp < 121476 then
                  if gsl_73z_cp < 121461 then
                    if gsl_73z_cp >= 121403 and gsl_73z_cp <= 121452 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 121461 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 121476 then
                    give yes
                  end
                  if gsl_73z_cp < 121505 then
                    if gsl_73z_cp >= 121499 and gsl_73z_cp <= 121503 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 121519 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 122886 then
                  give yes
                end
                if gsl_73z_cp < 122915 then
                  if gsl_73z_cp < 122907 then
                    if gsl_73z_cp >= 122888 and gsl_73z_cp <= 122904 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 122913 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 122916 then
                    give yes
                  end
                  if gsl_73z_cp < 123023 then
                    if gsl_73z_cp >= 122918 and gsl_73z_cp <= 122922 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 123023 then
                      give yes
                    end
                    give no
                  end
                end
              end
            else
              if gsl_73z_cp <= 123190 then
                give yes
              end
              if gsl_73z_cp < 125252 then
                if gsl_73z_cp < 124140 then
                  if gsl_73z_cp < 123628 then
                    if gsl_73z_cp == 123566 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 123631 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 124143 then
                    give yes
                  end
                  if gsl_73z_cp < 125136 then
                    if gsl_73z_cp >= 124398 and gsl_73z_cp <= 124399 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 125142 then
                      give yes
                    end
                    give no
                  end
                end
              else
                if gsl_73z_cp <= 125258 then
                  give yes
                end
                if gsl_73z_cp < 917536 then
                  if gsl_73z_cp < 917505 then
                    if gsl_73z_cp >= 127995 and gsl_73z_cp <= 127999 then
                      give yes
                    end
                    give no
                  else
                    if gsl_73z_cp <= 917505 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_73z_cp <= 917631 then
                    give yes
                  end
                  if gsl_73z_cp >= 917760 and gsl_73z_cp <= 917999 then
                    give yes
                  end
                  give no
                end
              end
            end
          end
        end
      end
    end
  end

  to is_wide_codepoint(gsl_73w_cp)
    if gsl_73w_cp < 94192 then
      if gsl_73w_cp < 10071 then
        if gsl_73w_cp < 9917 then
          if gsl_73w_cp < 9748 then
            if gsl_73w_cp < 9193 then
              if gsl_73w_cp < 8986 then
                if gsl_73w_cp >= 4352 and gsl_73w_cp <= 4447 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 8987 then
                  give yes
                end
                if gsl_73w_cp >= 9001 and gsl_73w_cp <= 9002 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 9196 then
                give yes
              end
              if gsl_73w_cp < 9203 then
                if gsl_73w_cp == 9200 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 9203 then
                  give yes
                end
                if gsl_73w_cp >= 9725 and gsl_73w_cp <= 9726 then
                  give yes
                end
                give no
              end
            end
          else
            if gsl_73w_cp <= 9749 then
              give yes
            end
            if gsl_73w_cp < 9866 then
              if gsl_73w_cp < 9800 then
                if gsl_73w_cp >= 9776 and gsl_73w_cp <= 9783 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 9811 then
                  give yes
                end
                if gsl_73w_cp == 9855 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 9871 then
                give yes
              end
              if gsl_73w_cp < 9889 then
                if gsl_73w_cp == 9875 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 9889 then
                  give yes
                end
                if gsl_73w_cp >= 9898 and gsl_73w_cp <= 9899 then
                  give yes
                end
                give no
              end
            end
          end
        else
          if gsl_73w_cp <= 9918 then
            give yes
          end
          if gsl_73w_cp < 9981 then
            if gsl_73w_cp < 9962 then
              if gsl_73w_cp < 9934 then
                if gsl_73w_cp >= 9924 and gsl_73w_cp <= 9925 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 9934 then
                  give yes
                end
                if gsl_73w_cp == 9940 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 9962 then
                give yes
              end
              if gsl_73w_cp < 9973 then
                if gsl_73w_cp >= 9970 and gsl_73w_cp <= 9971 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 9973 then
                  give yes
                end
                if gsl_73w_cp == 9978 then
                  give yes
                end
                give no
              end
            end
          else
            if gsl_73w_cp <= 9981 then
              give yes
            end
            if gsl_73w_cp < 10060 then
              if gsl_73w_cp < 9994 then
                if gsl_73w_cp == 9989 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 9995 then
                  give yes
                end
                if gsl_73w_cp == 10024 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 10060 then
                give yes
              end
              if gsl_73w_cp < 10067 then
                if gsl_73w_cp == 10062 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 10069 then
                  give yes
                end
                give no
              end
            end
          end
        end
      else
        if gsl_73w_cp <= 10071 then
          give yes
        end
        if gsl_73w_cp < 12688 then
          if gsl_73w_cp < 11931 then
            if gsl_73w_cp < 11035 then
              if gsl_73w_cp < 10160 then
                if gsl_73w_cp >= 10133 and gsl_73w_cp <= 10135 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 10160 then
                  give yes
                end
                if gsl_73w_cp == 10175 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 11036 then
                give yes
              end
              if gsl_73w_cp < 11093 then
                if gsl_73w_cp == 11088 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 11093 then
                  give yes
                end
                if gsl_73w_cp >= 11904 and gsl_73w_cp <= 11929 then
                  give yes
                end
                give no
              end
            end
          else
            if gsl_73w_cp <= 12019 then
              give yes
            end
            if gsl_73w_cp < 12353 then
              if gsl_73w_cp < 12272 then
                if gsl_73w_cp >= 12032 and gsl_73w_cp <= 12245 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 12329 then
                  give yes
                end
                if gsl_73w_cp >= 12334 and gsl_73w_cp <= 12350 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 12438 then
                give yes
              end
              if gsl_73w_cp < 12549 then
                if gsl_73w_cp >= 12443 and gsl_73w_cp <= 12543 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 12591 then
                  give yes
                end
                if gsl_73w_cp >= 12593 and gsl_73w_cp <= 12686 then
                  give yes
                end
                give no
              end
            end
          end
        else
          if gsl_73w_cp <= 12773 then
            give yes
          end
          if gsl_73w_cp < 65040 then
            if gsl_73w_cp < 42128 then
              if gsl_73w_cp < 12832 then
                if gsl_73w_cp >= 12783 and gsl_73w_cp <= 12830 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 12871 then
                  give yes
                end
                if gsl_73w_cp >= 12880 and gsl_73w_cp <= 42124 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 42182 then
                give yes
              end
              if gsl_73w_cp < 44032 then
                if gsl_73w_cp >= 43360 and gsl_73w_cp <= 43388 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 55203 then
                  give yes
                end
                if gsl_73w_cp >= 63744 and gsl_73w_cp <= 64255 then
                  give yes
                end
                give no
              end
            end
          else
            if gsl_73w_cp <= 65049 then
              give yes
            end
            if gsl_73w_cp < 65281 then
              if gsl_73w_cp < 65108 then
                if gsl_73w_cp >= 65072 and gsl_73w_cp <= 65106 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 65126 then
                  give yes
                end
                if gsl_73w_cp >= 65128 and gsl_73w_cp <= 65131 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 65376 then
                give yes
              end
              if gsl_73w_cp < 94176 then
                if gsl_73w_cp >= 65504 and gsl_73w_cp <= 65510 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 94179 then
                  give yes
                end
                give no
              end
            end
          end
        end
      end
    else
      if gsl_73w_cp <= 94193 then
        give yes
      end
      if gsl_73w_cp < 127988 then
        if gsl_73w_cp < 127183 then
          if gsl_73w_cp < 110898 then
            if gsl_73w_cp < 110576 then
              if gsl_73w_cp < 100352 then
                if gsl_73w_cp >= 94208 and gsl_73w_cp <= 100343 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 101589 then
                  give yes
                end
                if gsl_73w_cp >= 101631 and gsl_73w_cp <= 101640 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 110579 then
                give yes
              end
              if gsl_73w_cp < 110589 then
                if gsl_73w_cp >= 110581 and gsl_73w_cp <= 110587 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 110590 then
                  give yes
                end
                if gsl_73w_cp >= 110592 and gsl_73w_cp <= 110882 then
                  give yes
                end
                give no
              end
            end
          else
            if gsl_73w_cp <= 110898 then
              give yes
            end
            if gsl_73w_cp < 110960 then
              if gsl_73w_cp < 110933 then
                if gsl_73w_cp >= 110928 and gsl_73w_cp <= 110930 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 110933 then
                  give yes
                end
                if gsl_73w_cp >= 110948 and gsl_73w_cp <= 110951 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 111355 then
                give yes
              end
              if gsl_73w_cp < 119648 then
                if gsl_73w_cp >= 119552 and gsl_73w_cp <= 119638 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 119670 then
                  give yes
                end
                if gsl_73w_cp == 126980 then
                  give yes
                end
                give no
              end
            end
          end
        else
          if gsl_73w_cp <= 127183 then
            give yes
          end
          if gsl_73w_cp < 127744 then
            if gsl_73w_cp < 127504 then
              if gsl_73w_cp < 127377 then
                if gsl_73w_cp == 127374 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 127386 then
                  give yes
                end
                if gsl_73w_cp >= 127488 and gsl_73w_cp <= 127490 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 127547 then
                give yes
              end
              if gsl_73w_cp < 127568 then
                if gsl_73w_cp >= 127552 and gsl_73w_cp <= 127560 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 127569 then
                  give yes
                end
                if gsl_73w_cp >= 127584 and gsl_73w_cp <= 127589 then
                  give yes
                end
                give no
              end
            end
          else
            if gsl_73w_cp <= 127776 then
              give yes
            end
            if gsl_73w_cp < 127904 then
              if gsl_73w_cp < 127799 then
                if gsl_73w_cp >= 127789 and gsl_73w_cp <= 127797 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 127868 then
                  give yes
                end
                if gsl_73w_cp >= 127870 and gsl_73w_cp <= 127891 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 127946 then
                give yes
              end
              if gsl_73w_cp < 127968 then
                if gsl_73w_cp >= 127951 and gsl_73w_cp <= 127955 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 127984 then
                  give yes
                end
                give no
              end
            end
          end
        end
      else
        if gsl_73w_cp <= 127988 then
          give yes
        end
        if gsl_73w_cp < 128747 then
          if gsl_73w_cp < 128405 then
            if gsl_73w_cp < 128255 then
              if gsl_73w_cp < 128064 then
                if gsl_73w_cp >= 127992 and gsl_73w_cp <= 128062 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 128064 then
                  give yes
                end
                if gsl_73w_cp >= 128066 and gsl_73w_cp <= 128252 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 128317 then
                give yes
              end
              if gsl_73w_cp < 128336 then
                if gsl_73w_cp >= 128331 and gsl_73w_cp <= 128334 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 128359 then
                  give yes
                end
                if gsl_73w_cp == 128378 then
                  give yes
                end
                give no
              end
            end
          else
            if gsl_73w_cp <= 128406 then
              give yes
            end
            if gsl_73w_cp < 128716 then
              if gsl_73w_cp < 128507 then
                if gsl_73w_cp == 128420 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 128591 then
                  give yes
                end
                if gsl_73w_cp >= 128640 and gsl_73w_cp <= 128709 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 128716 then
                give yes
              end
              if gsl_73w_cp < 128725 then
                if gsl_73w_cp >= 128720 and gsl_73w_cp <= 128722 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 128727 then
                  give yes
                end
                if gsl_73w_cp >= 128732 and gsl_73w_cp <= 128735 then
                  give yes
                end
                give no
              end
            end
          end
        else
          if gsl_73w_cp <= 128748 then
            give yes
          end
          if gsl_73w_cp < 129664 then
            if gsl_73w_cp < 129292 then
              if gsl_73w_cp < 128992 then
                if gsl_73w_cp >= 128756 and gsl_73w_cp <= 128764 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 129003 then
                  give yes
                end
                if gsl_73w_cp == 129008 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 129338 then
                give yes
              end
              if gsl_73w_cp < 129351 then
                if gsl_73w_cp >= 129340 and gsl_73w_cp <= 129349 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 129535 then
                  give yes
                end
                if gsl_73w_cp >= 129648 and gsl_73w_cp <= 129660 then
                  give yes
                end
                give no
              end
            end
          else
            if gsl_73w_cp <= 129673 then
              give yes
            end
            if gsl_73w_cp < 129776 then
              if gsl_73w_cp < 129742 then
                if gsl_73w_cp >= 129679 and gsl_73w_cp <= 129734 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 129756 then
                  give yes
                end
                if gsl_73w_cp >= 129759 and gsl_73w_cp <= 129769 then
                  give yes
                end
                give no
              end
            else
              if gsl_73w_cp <= 129784 then
                give yes
              end
              if gsl_73w_cp < 196608 then
                if gsl_73w_cp >= 131072 and gsl_73w_cp <= 196605 then
                  give yes
                end
                give no
              else
                if gsl_73w_cp <= 262141 then
                  give yes
                end
                give no
              end
            end
          end
        end
      end
    end
  end

  to cell_width_for_codepoint(gsl_73_cp)
    if is_zero_width_codepoint(gsl_73_cp) then
      give 0
    end
    if gsl_73_cp >= 127462 and gsl_73_cp <= 127487 then
      give 1
    end
    if is_wide_codepoint(gsl_73_cp) then
      give 2
    end
    give 1
  end

  to cluster_cell_width(gsl_74_cluster)
    if is_printable_ascii_text(gsl_74_cluster) then
      give length of gsl_74_cluster
    end
    let gsl_74_buf = bytes.from_text(gsl_74_cluster)
    let gsl_74_n = length of gsl_74_buf
    let gsl_74_pos = 0
    let gsl_74_seen = 0
    let gsl_74_total = 0
    let gsl_74_has_zwj = no
    let gsl_74_has_keycap = no
    let gsl_74_has_emoji = no
    let gsl_74_has_vs16 = no
    let gsl_74_emoji_count = 0
    let gsl_74_base_count = 0
    let gsl_74_prev_cp = -1
    while gsl_74_pos < gsl_74_n and gsl_74_seen < max_grapheme_cluster_codepoints_value()
      let gsl_74_step = utf8_char_step(gsl_74_buf, gsl_74_n, gsl_74_pos)
      if gsl_74_step <= 0 then
        set gsl_74_pos to gsl_74_pos + 1
      else
        let gsl_74_cp = codepoint_from_bytes(gsl_74_buf, gsl_74_pos, gsl_74_step)
        let gsl_74_cw = cell_width_for_codepoint(gsl_74_cp)
        if gsl_74_cw > 0 then
          set gsl_74_base_count to gsl_74_base_count + 1
        end
        if gsl_74_cp == 8205 then
          set gsl_74_has_zwj to yes
        end
        if gsl_74_cp == 8419 then
          set gsl_74_has_keycap to yes
        end
        if gsl_74_cp == 65039 then
          set gsl_74_has_vs16 to yes
        end
        if is_emoji_zwj_codepoint(gsl_74_cp) and gsl_74_cw > 0 then
          set gsl_74_has_emoji to yes
          if gsl_74_seen == 0 then
            set gsl_74_emoji_count to gsl_74_emoji_count + 1
          else
            if gsl_74_prev_cp != 8205 and not (gsl_74_prev_cp >= 127995 and gsl_74_prev_cp <= 127999) then
              set gsl_74_emoji_count to gsl_74_emoji_count + 1
            end
          end
        end
        set gsl_74_total to gsl_74_total + gsl_74_cw
        set gsl_74_prev_cp to gsl_74_cp
        set gsl_74_pos to gsl_74_pos + gsl_74_step
        set gsl_74_seen to gsl_74_seen + 1
      end
    end
    if gsl_74_has_keycap and gsl_74_base_count > 0 then
      give 2
    end
    if gsl_74_has_zwj and gsl_74_has_emoji then
      if gsl_74_emoji_count <= max_zwj_emoji_components_value() then
        give 2
      end
      give 2 * gsl_74_emoji_count
    end
    if gsl_74_has_vs16 and gsl_74_has_emoji then
      give 2
    end
    give gsl_74_total
  end

  to cell_width_of_clean_text(gsl_75_clean)
    if is_printable_ascii_text(gsl_75_clean) then
      give length of gsl_75_clean
    end
    let gsl_75_clusters = text.graphemes(gsl_75_clean)
    let gsl_75_n = length of gsl_75_clusters
    let gsl_75_i = 0
    let gsl_75_total = 0
    while gsl_75_i < gsl_75_n
      set gsl_75_total to gsl_75_total + cluster_cell_width(gsl_75_clusters[gsl_75_i])
      set gsl_75_i to gsl_75_i + 1
    end
    give gsl_75_total
  end

  to cell_width_of_text(gsl_75_value)
    give cell_width_of_clean_text(sanitize_line(gsl_75_value))
  end

  public to text_width(gsl_64_in)
    give cell_width_of_clean_text(sanitize_line(gsl_64_in))
  end

  to plain_safe_width_codepoint(gsl_76p_cp)
    if gsl_76p_cp >= 32 and gsl_76p_cp <= 126 then
      give 1
    end
    if gsl_76p_cp >= 192 and gsl_76p_cp <= 383 and gsl_76p_cp != 173 then
      give 1
    end
    if (gsl_76p_cp >= 1024 and gsl_76p_cp < 1155) or (gsl_76p_cp > 1161 and gsl_76p_cp <= 1279) then
      give 1
    end
    if gsl_76p_cp >= 12353 and gsl_76p_cp <= 12438 then
      give 2
    end
    if gsl_76p_cp >= 12449 and gsl_76p_cp <= 12538 then
      give 2
    end
    if gsl_76p_cp >= 19968 and gsl_76p_cp <= 40959 then
      give 2
    end
    if gsl_76p_cp >= 44032 and gsl_76p_cp <= 55203 then
      give 2
    end
    if gsl_76p_cp >= 65281 and gsl_76p_cp <= 65374 then
      give 2
    end
    give 0
  end

  to truncate_plain_safe_parts(gsl_76p_clean, gsl_76p_w)
    // Fast path for the common plain ASCII and CJK (U+4E00..U+9FFF) cases.
    // Stop as soon as the visible width is full and the next codepoint is a
    // base character, since any combining mark attached to the last kept
    // character must appear immediately after it. Other scripts fall back to
    // the full validation scanner.
    let gsl_76p_buf = bytes.from_text(gsl_76p_clean)
    let gsl_76p_n = length of gsl_76p_buf
    let gsl_76p_pos = 0
    let gsl_76p_chars = 0
    let gsl_76p_used = 0
    while gsl_76p_pos < gsl_76p_n
      let gsl_76p_b0 = gsl_76p_buf[gsl_76p_pos]
      if gsl_76p_b0 >= 32 and gsl_76p_b0 <= 126 then
        if gsl_76p_used + 1 > gsl_76p_w then
          give {ok: yes, text: text.slice(gsl_76p_clean, 0, gsl_76p_chars), width: gsl_76p_used}
        end
        set gsl_76p_used to gsl_76p_used + 1
        set gsl_76p_chars to gsl_76p_chars + 1
        set gsl_76p_pos to gsl_76p_pos + 1
      else
        if gsl_76p_b0 >= 228 and gsl_76p_b0 <= 233 then
          // U+4E00..U+9FFF encodes as E4 B8 80 .. E9 BF BF.
          if gsl_76p_pos + 2 >= gsl_76p_n then
            give truncate_plain_safe_parts_slow(gsl_76p_clean, gsl_76p_w)
          end
          let gsl_76p_b1 = gsl_76p_buf[gsl_76p_pos + 1]
          let gsl_76p_b2 = gsl_76p_buf[gsl_76p_pos + 2]
          let gsl_76p_cjk = no
          if gsl_76p_b1 >= 128 and gsl_76p_b1 <= 191 and gsl_76p_b2 >= 128 and gsl_76p_b2 <= 191 then
            if gsl_76p_b0 == 228 then
              if gsl_76p_b1 >= 184 then
                set gsl_76p_cjk to yes
              end
            else
              set gsl_76p_cjk to yes
            end
          end
          if not gsl_76p_cjk then
            give truncate_plain_safe_parts_slow(gsl_76p_clean, gsl_76p_w)
          end
          if gsl_76p_used + 2 > gsl_76p_w then
            give {ok: yes, text: text.slice(gsl_76p_clean, 0, gsl_76p_chars), width: gsl_76p_used}
          end
          set gsl_76p_used to gsl_76p_used + 2
          set gsl_76p_chars to gsl_76p_chars + 1
          set gsl_76p_pos to gsl_76p_pos + 3
        else
          give truncate_plain_safe_parts_slow(gsl_76p_clean, gsl_76p_w)
        end
      end
    end
    give {ok: yes, text: text.slice(gsl_76p_clean, 0, gsl_76p_chars), width: gsl_76p_used}
  end

  to truncate_plain_safe_parts_slow(gsl_76p_clean, gsl_76p_w)
    let gsl_76p_buf = bytes.from_text(gsl_76p_clean)
    let gsl_76p_n = length of gsl_76p_buf
    let gsl_76p_pos = 0
    let gsl_76p_chars = 0
    let gsl_76p_used = 0
    let gsl_76p_overflow = no
    // Validate the entire string in one pass so trailing combining marks,
    // variation selectors, or ZWJ clusters force the grapheme path even when
    // the visible width was already filled.
    while gsl_76p_pos < gsl_76p_n
      // Match utf8_char_step exactly (reject overlongs/surrogates too).
      let gsl_76p_st = utf8_char_step(gsl_76p_buf, gsl_76p_n, gsl_76p_pos)
      if gsl_76p_st == 0 then
        give {ok: no, text: "", width: 0}
      end
      let gsl_76p_cp = codepoint_from_bytes(gsl_76p_buf, gsl_76p_pos, gsl_76p_st)
      let gsl_76p_step = gsl_76p_st
      let gsl_76p_cw = plain_safe_width_codepoint(gsl_76p_cp)
      if gsl_76p_cw == 0 then
        give {ok: no, text: "", width: 0}
      end
      if not gsl_76p_overflow then
        if gsl_76p_used + gsl_76p_cw > gsl_76p_w then
          set gsl_76p_overflow to yes
        else
          set gsl_76p_used to gsl_76p_used + gsl_76p_cw
          set gsl_76p_chars to gsl_76p_chars + 1
        end
      end
      set gsl_76p_pos to gsl_76p_pos + gsl_76p_step
    end
    give {ok: yes, text: text.slice(gsl_76p_clean, 0, gsl_76p_chars), width: gsl_76p_used}
  end

  to truncate_clean_parts(gsl_76_clean, gsl_76_w)
    if gsl_76_w <= 0 then
      give {text: "", width: 0}
    end
    if is_printable_ascii_text(gsl_76_clean) then
      let gsl_76_alen = length of gsl_76_clean
      if gsl_76_alen <= gsl_76_w then
        give {text: gsl_76_clean, width: gsl_76_alen}
      end
      give {text: text.slice(gsl_76_clean, 0, gsl_76_w), width: gsl_76_w}
    end
    let gsl_76_plain = truncate_plain_safe_parts(gsl_76_clean, gsl_76_w)
    if gsl_76_plain.ok then
      give {text: gsl_76_plain.text, width: gsl_76_plain.width}
    end
    let gsl_76_clusters = text.graphemes(gsl_76_clean)
    let gsl_76_keep = []
    let gsl_76_used = 0
    let gsl_76_i = 0
    let gsl_76_n = length of gsl_76_clusters
    while gsl_76_i < gsl_76_n and gsl_76_used < gsl_76_w
      let gsl_76_cw = cluster_cell_width(gsl_76_clusters[gsl_76_i])
      if gsl_76_cw <= 0 then
        // Drop standalone zero-width clusters instead of emitting hidden marks
        // that could attach to the preceding marker or prefix cell.
        set gsl_76_i to gsl_76_i + 1
      else
        if gsl_76_used + gsl_76_cw > gsl_76_w then
          break
        end
        set gsl_76_keep to push(gsl_76_keep, gsl_76_clusters[gsl_76_i])
        set gsl_76_used to gsl_76_used + gsl_76_cw
        set gsl_76_i to gsl_76_i + 1
      end
    end
    give {text: join(gsl_76_keep, ""), width: gsl_76_used}
  end

  to label_char_limit(gsl_76b_width)
    if gsl_76b_width <= 0 then
      give 0
    end
    // A label is budgeted in cells, but UTF-8 grapheme clusters can contain up
    // to max_grapheme_cluster_codepoints_value() codepoints. Prefer a
    // grapheme-aware budget so dense valid ZWJ/combining rows fill the width.
    let gsl_76b_limit = gsl_76b_width * max_grapheme_cluster_codepoints_value() + 64
    if gsl_76b_limit > max_label_chars_value() then
      set gsl_76b_limit to max_label_chars_value()
    end
    give gsl_76b_limit
  end

  public to truncate_text(gsl_76_value, gsl_76_width)
    let gsl_76_w = clamp_whole(gsl_76_width, 0, 0, max_text_width_value())
    if gsl_76_w == 0 then
      give ""
    end
    let gsl_76_limit = label_char_limit(gsl_76_w)
    let gsl_76_s = sanitize_limited(gsl_76_value, gsl_76_limit)
    let gsl_76_parts = truncate_clean_parts(gsl_76_s, gsl_76_w)
    give gsl_76_parts.text
  end

  to fit_clean_text(gsl_77b_clean, gsl_77b_width)
    let gsl_77b_w = clamp_whole(gsl_77b_width, 0, 0, max_text_width_value())
    if gsl_77b_w == 0 then
      give ""
    end
    let gsl_77b_parts = truncate_clean_parts(gsl_77b_clean, gsl_77b_w)
    let gsl_77b_pad = gsl_77b_w - gsl_77b_parts.width
    if gsl_77b_pad > 0 then
      give gsl_77b_parts.text + spaces(gsl_77b_pad)
    end
    give gsl_77b_parts.text
  end

  public to fit_text(gsl_77_value, gsl_77_width)
    let gsl_77_w = clamp_whole(gsl_77_width, 0, 0, max_text_width_value())
    if gsl_77_w == 0 then
      give ""
    end
    let gsl_77_limit = label_char_limit(gsl_77_w)
    let gsl_77_clean = sanitize_limited(gsl_77_value, gsl_77_limit)
    give fit_clean_text(gsl_77_clean, gsl_77_w)
  end

  public to marker_text(gsl_78_marker)
    if not (is_text(gsl_78_marker)) then
      give "> "
    end
    let gsl_78_clean = sanitize_limited(gsl_78_marker, 64)
    if length of gsl_78_clean == 0 then
      give "> "
    end
    if length of gsl_78_clean > max_marker_chars_value() then
      set gsl_78_clean to trim_text_chars(gsl_78_clean, max_marker_chars_value())
    end
    let gsl_78_cut = truncate_clean_parts(gsl_78_clean, max_marker_cells_value()).text
    if length of gsl_78_cut == 0 or cell_width_of_clean_text(gsl_78_cut) == 0 then
      give "> "
    end
    give gsl_78_cut
  end

  public to marker_blank(gsl_79_marker)
    let gsl_79_m = marker_text(gsl_79_marker)
    give spaces(cell_width_of_clean_text(gsl_79_m))
  end

  to label_cost(gsl_81b_value, gsl_81b_limit)
    if gsl_81b_value is nothing then
      give 0
    end
    if is_text(gsl_81b_value) then
      if length of gsl_81b_value > gsl_81b_limit then
        give gsl_81b_limit
      end
      give length of gsl_81b_value
    end
    if is_number(gsl_81b_value) then
      let gsl_81b_n = length of to_text(gsl_81b_value)
      if gsl_81b_n > gsl_81b_limit then
        give gsl_81b_limit
      end
      give gsl_81b_n
    end
    if type_of(gsl_81b_value) == "yes/no" then
      if gsl_81b_limit < 4 then
        give gsl_81b_limit
      end
      give 4
    end
    if is_list(gsl_81b_value) or is_record(gsl_81b_value) then
      give gsl_81b_limit
    end
    give 0
  end

  to bound_label_input(gsl_81c_value)
    if not (is_text(gsl_81c_value)) then
      give gsl_81c_value
    end
    let gsl_81c_cap = max_row_sanitize_chars_value()
    if length of gsl_81c_value > gsl_81c_cap then
      give text.slice(gsl_81c_value, 0, gsl_81c_cap)
    end
    give gsl_81c_value
  end

  to sanitize_label_capped_with_cap(gsl_81c_value, gsl_81c_limit, gsl_81c_cap)
    let gsl_81c_lim = clamp_whole(gsl_81c_limit, 0, 0, max_label_chars_value())
    let gsl_81c_input = gsl_81c_value
    if is_text(gsl_81c_input) then
      let gsl_81c_bound = clamp_whole(gsl_81c_cap, 0, 0, max_label_chars_value() + max_sanitize_chars_value())
      if length of gsl_81c_input > gsl_81c_bound then
        set gsl_81c_input to text.slice(gsl_81c_input, 0, gsl_81c_bound)
      end
    end
    let gsl_81c_clean = ""
    let gsl_81c_cost = 0
    try
      set gsl_81c_clean to sanitize_limited(gsl_81c_input, gsl_81c_lim)
      set gsl_81c_cost to label_cost(gsl_81c_input, gsl_81c_lim)
    catch gsl_81c_err
      set gsl_81c_clean to ""
      set gsl_81c_cost to gsl_81c_lim
    end
    give {text: gsl_81c_clean, cost: gsl_81c_cost}
  end

  to sanitize_label_capped(gsl_81c_value, gsl_81c_limit)
    give sanitize_label_capped_with_cap(gsl_81c_value, gsl_81c_limit, max_row_sanitize_chars_value())
  end

  to safe_label_capped(gsl_81_label_fn, gsl_81_index, gsl_81_limit)
    if type_of(gsl_81_label_fn) != "function" then
      give {text: "", cost: 0}
    end
    let gsl_81_lim = clamp_whole(gsl_81_limit, 0, 0, max_label_chars_value())
    let gsl_81_clean = ""
    let gsl_81_cost = 0
    try
      let gsl_81_out = bound_label_input(gsl_81_label_fn(gsl_81_index))
      set gsl_81_clean to sanitize_limited(gsl_81_out, gsl_81_lim)
      set gsl_81_cost to label_cost(gsl_81_out, gsl_81_lim)
    catch gsl_81_err
      set gsl_81_clean to ""
      set gsl_81_cost to gsl_81_lim
    end
    give {text: gsl_81_clean, cost: gsl_81_cost}
  end

  to sanitize_row_output_capped_with_cap(gsl_89o_out, gsl_89o_width, gsl_89o_limit, gsl_89o_cap)
    let gsl_89o_lim = clamp_whole(gsl_89o_limit, 0, 0, max_label_chars_value())
    let gsl_89o_probe_len = 0
    if is_text(gsl_89o_out) and gsl_89o_width > 0 then
      set gsl_89o_probe_len to gsl_89o_width
      if gsl_89o_probe_len > gsl_89o_lim then
        set gsl_89o_probe_len to gsl_89o_lim
      end
      let gsl_89o_probe = gsl_89o_out
      if length of gsl_89o_out > gsl_89o_probe_len then
        set gsl_89o_probe to text.slice(gsl_89o_out, 0, gsl_89o_probe_len)
      end
      if is_printable_ascii_text(gsl_89o_probe) then
        give {text: gsl_89o_probe, cost: length of gsl_89o_probe}
      end
      if is_plain_safe_text(gsl_89o_probe) then
        give {text: gsl_89o_probe, cost: length of gsl_89o_probe}
      end
    end
    let gsl_89o_res = sanitize_label_capped_with_cap(gsl_89o_out, gsl_89o_lim, gsl_89o_cap)
    give {text: gsl_89o_res.text, cost: gsl_89o_res.cost}
  end

  to sanitize_row_output_capped(gsl_89o_out, gsl_89o_width, gsl_89o_limit)
    give sanitize_row_output_capped_with_cap(gsl_89o_out, gsl_89o_width, gsl_89o_limit, max_row_sanitize_chars_value())
  end

  to sanitize_row_value_capped_with_cap(gsl_89v_value, gsl_89v_width, gsl_89v_limit, gsl_89v_cap)
    let gsl_89v_res = sanitize_row_output_capped_with_cap(gsl_89v_value, gsl_89v_width, gsl_89v_limit, gsl_89v_cap)
    give {text: gsl_89v_res.text, cost: gsl_89v_res.cost}
  end

  to sanitize_row_value_capped(gsl_89v_value, gsl_89v_width, gsl_89v_limit)
    let gsl_89v_res = sanitize_row_output_capped(gsl_89v_value, gsl_89v_width, gsl_89v_limit)
    give {text: gsl_89v_res.text, cost: gsl_89v_res.cost}
  end

  to safe_row_label_capped(gsl_89_label_fn, gsl_89_index, gsl_89_width, gsl_89_limit)
    if type_of(gsl_89_label_fn) != "function" then
      give {text: "", cost: 0}
    end
    let gsl_89_lim = clamp_whole(gsl_89_limit, 0, 0, max_label_chars_value())
    let gsl_89_clean = ""
    let gsl_89_cost = 0
    try
      let gsl_89_out = gsl_89_label_fn(gsl_89_index)
      let gsl_89_res = sanitize_row_output_capped(gsl_89_out, gsl_89_width, gsl_89_lim)
      set gsl_89_clean to gsl_89_res.text
      set gsl_89_cost to gsl_89_res.cost
    catch gsl_89_err
      set gsl_89_clean to ""
      set gsl_89_cost to gsl_89_lim
    end
    give {text: gsl_89_clean, cost: gsl_89_cost}
  end

  to tui_row_clean(gsl_80_index, gsl_80_clean_label, gsl_80_selected, gsl_80_w, gsl_80_m, gsl_80_marker_count)
    if gsl_80_w <= 0 then
      give ""
    end
    let gsl_80_is_selected = no
    if is_number(gsl_80_selected) then
      if gsl_80_selected == gsl_80_index then
        set gsl_80_is_selected to yes
      end
    end
    if gsl_80_w <= gsl_80_marker_count then
      let gsl_80_tiny_prefix = spaces(gsl_80_marker_count)
      if gsl_80_is_selected then
        set gsl_80_tiny_prefix to gsl_80_m
      end
      give fit_clean_text(gsl_80_tiny_prefix, gsl_80_w)
    end
    let gsl_80_prefix = spaces(gsl_80_marker_count)
    if gsl_80_is_selected then
      set gsl_80_prefix to gsl_80_m
    end
    let gsl_80_label_w = gsl_80_w - gsl_80_marker_count
    if length of gsl_80_clean_label == 0 then
      give gsl_80_prefix + spaces(gsl_80_label_w)
    end
    give gsl_80_prefix + fit_clean_text(gsl_80_clean_label, gsl_80_label_w)
  end

  to truncate_graphemes_by_chars(gsl_88g_text, gsl_88g_max)
    let gsl_88g_lim = clamp_whole(gsl_88g_max, 0, 0, max_frame_text_chars_value())
    if gsl_88g_lim <= 0 then
      give ""
    end
    if length of gsl_88g_text <= gsl_88g_lim then
      give gsl_88g_text
    end
    let gsl_88g_clusters = text.graphemes(gsl_88g_text)
    let gsl_88g_out = []
    let gsl_88g_used = 0
    let gsl_88g_i = 0
    while gsl_88g_i < length of gsl_88g_clusters
      let gsl_88g_c = gsl_88g_clusters[gsl_88g_i]
      let gsl_88g_clen = length of gsl_88g_c
      if gsl_88g_used + gsl_88g_clen > gsl_88g_lim then
        break
      end
      set gsl_88g_out to push(gsl_88g_out, gsl_88g_c)
      set gsl_88g_used to gsl_88g_used + gsl_88g_clen
      set gsl_88g_i to gsl_88g_i + 1
    end
    give join(gsl_88g_out, "")
  end

  to frame_row_char_budget(gsl_88b_height)
    let gsl_88b_rows = clamp_whole(gsl_88b_height, 1, 1, max_height_value())
    let gsl_88b_budget = floor(max_frame_text_chars_value() / gsl_88b_rows)
    if gsl_88b_budget < 1 then
      set gsl_88b_budget to 1
    end
    give gsl_88b_budget
  end

  to tui_row_budgeted(gsl_88_index, gsl_88_clean_label, gsl_88_selected, gsl_88_w, gsl_88_m, gsl_88_marker_count, gsl_88_budget)
    let gsl_88_remaining = clamp_whole(gsl_88_budget, 0, 0, max_frame_text_chars_value())
    if gsl_88_remaining <= 0 or gsl_88_w <= 0 then
      give {text: "", cost: 0}
    end
    let gsl_88_use_w = gsl_88_w
    if gsl_88_use_w > gsl_88_remaining then
      set gsl_88_use_w to gsl_88_remaining
    end
    let gsl_88_line = tui_row_clean(gsl_88_index, gsl_88_clean_label, gsl_88_selected, gsl_88_use_w, gsl_88_m, gsl_88_marker_count)
    // Dense grapheme clusters can carry more characters than cells. Keep the
    // aggregate frame text budget a hard character bound without splitting a
    // grapheme cluster.
    if length of gsl_88_line > gsl_88_remaining then
      set gsl_88_line to truncate_graphemes_by_chars(gsl_88_line, gsl_88_remaining)
    end
    give {text: gsl_88_line, cost: length of gsl_88_line}
  end

  public to tui_row(gsl_80_index, gsl_80_label, gsl_80_selected, gsl_80_width, gsl_80_marker)
    let gsl_80_w = clamp_whole(gsl_80_width, 0, 0, max_text_width_value())
    if gsl_80_w == 0 then
      give ""
    end
    let gsl_80_m = marker_text(gsl_80_marker)
    let gsl_80_mc = cell_width_of_clean_text(gsl_80_m)
    let gsl_80_label_w = gsl_80_w - gsl_80_mc
    let gsl_80_limit = label_char_limit(gsl_80_label_w)
    let gsl_80_clean = sanitize_label_capped(gsl_80_label, gsl_80_limit).text
    give tui_row_clean(gsl_80_index, gsl_80_clean, gsl_80_selected, gsl_80_w, gsl_80_m, gsl_80_mc)
  end

  to safe_label(gsl_81_label_fn, gsl_81_index)
    give safe_label_capped(gsl_81_label_fn, gsl_81_index, max_label_chars_value()).text
  end

  public to tui_rows_with(items, state, width, marker)
    let gsl_50_s = clamp_state(state)
    let gsl_50_window = visible_range(gsl_50_s)
    let gsl_50_w = clamp_whole(width, 0, 0, max_text_width_value())
    let gsl_50_rows = []
    if gsl_50_s.height == 0 then
      give gsl_50_rows
    end
    let gsl_50_available = 0
    if is_list(items) then
      set gsl_50_available to length of items
    end
    let gsl_50_m = marker_text(marker)
    let gsl_50_mc = cell_width_of_clean_text(gsl_50_m)
    let gsl_50_budget = frame_row_char_budget(gsl_50_s.height)
    let gsl_50_row_offset = 0
    let gsl_50_idx = gsl_50_window.start
    let gsl_50_cache_valid = no
    let gsl_50_cache_raw = nothing
    let gsl_50_cache_limit = -1
    let gsl_50_cache_text = ""
    let gsl_50_scan_extra = max_label_chars_value()
    while gsl_50_row_offset < gsl_50_s.height
      let gsl_50_label = ""
      if gsl_50_budget > 0 and gsl_50_idx < gsl_50_s.total and gsl_50_idx < gsl_50_available then
        let gsl_50_limit = label_char_limit(gsl_50_w - gsl_50_mc)
        if gsl_50_limit > gsl_50_budget then
          set gsl_50_limit to gsl_50_budget
        end
        let gsl_50_raw = items[gsl_50_idx]
        let gsl_50_sample = ""
        if is_text(gsl_50_raw) then
          if length of gsl_50_raw <= gsl_50_limit then
            set gsl_50_sample to gsl_50_raw
          else
            set gsl_50_sample to text.slice(gsl_50_raw, 0, gsl_50_limit)
          end
        end
        if is_text(gsl_50_raw) and gsl_50_cache_valid and gsl_50_cache_limit == gsl_50_limit and gsl_50_sample == gsl_50_cache_raw then
          set gsl_50_label to gsl_50_cache_text
        else
          let gsl_50_scan_cap = max_sanitize_chars_value() + gsl_50_scan_extra
          if is_text(gsl_50_raw) then
            let gsl_50_raw_n = length of gsl_50_raw
            if gsl_50_raw_n > max_sanitize_chars_value() then
              let gsl_50_used = gsl_50_raw_n
              if gsl_50_used > gsl_50_scan_cap then
                set gsl_50_used to gsl_50_scan_cap
              end
              let gsl_50_extra_used = gsl_50_used - max_sanitize_chars_value()
              if gsl_50_extra_used > gsl_50_scan_extra then
                set gsl_50_extra_used to gsl_50_scan_extra
              end
              set gsl_50_scan_extra to gsl_50_scan_extra - gsl_50_extra_used
            end
          end
          let gsl_50_res = sanitize_row_value_capped_with_cap(gsl_50_raw, gsl_50_w - gsl_50_mc, gsl_50_limit, gsl_50_scan_cap)
          set gsl_50_label to gsl_50_res.text
          let gsl_50_can_cache = no
          if is_text(gsl_50_raw) then
            if length of gsl_50_raw <= gsl_50_limit then
              set gsl_50_can_cache to yes
            else
              if is_printable_ascii_text(gsl_50_sample) or is_plain_safe_text(gsl_50_sample) then
                set gsl_50_can_cache to yes
              end
            end
          end
          if gsl_50_can_cache then
            set gsl_50_cache_valid to yes
            set gsl_50_cache_raw to gsl_50_sample
            set gsl_50_cache_limit to gsl_50_limit
            set gsl_50_cache_text to gsl_50_label
          else
            set gsl_50_cache_valid to no
          end
        end
      end
      let gsl_50_row = tui_row_budgeted(gsl_50_idx, gsl_50_label, gsl_50_s.selected, gsl_50_w, gsl_50_m, gsl_50_mc, gsl_50_budget)
      set gsl_50_rows to push(gsl_50_rows, gsl_50_row.text)
      set gsl_50_idx to gsl_50_idx + 1
      set gsl_50_row_offset to gsl_50_row_offset + 1
    end
    give gsl_50_rows
  end

  public to tui_rows(items, state, width)
    give tui_rows_with(items, state, width, "> ")
  end

  public to tui_rows_virtual_with(state, width, marker, label_fn)
    let gsl_52_s = clamp_state(state)
    let gsl_52_w = clamp_whole(width, 0, 0, max_text_width_value())
    let gsl_52_rows = []
    if gsl_52_s.height == 0 then
      give gsl_52_rows
    end
    let gsl_52_m = marker_text(marker)
    let gsl_52_mc = cell_width_of_clean_text(gsl_52_m)
    let gsl_52_budget = frame_row_char_budget(gsl_52_s.height)
    let gsl_52_row_offset = 0
    let gsl_52_idx = gsl_52_s.scroll_top
    let gsl_52_cache_valid = no
    let gsl_52_cache_raw = nothing
    let gsl_52_cache_limit = -1
    let gsl_52_cache_text = ""
    let gsl_52_callable = type_of(label_fn) == "function"
    let gsl_52_scan_extra = max_label_chars_value()
    while gsl_52_row_offset < gsl_52_s.height
      let gsl_52_label = ""
      if gsl_52_budget > 0 and gsl_52_idx < gsl_52_s.total and gsl_52_callable then
        let gsl_52_limit = label_char_limit(gsl_52_w - gsl_52_mc)
        if gsl_52_limit > gsl_52_budget then
          set gsl_52_limit to gsl_52_budget
        end
        let gsl_52_out = nothing
        let gsl_52_failed = no
        try
          set gsl_52_out to label_fn(gsl_52_idx)
        catch gsl_52_err
          set gsl_52_failed to yes
        end
        if not gsl_52_failed then
          let gsl_52_sample = ""
          if is_text(gsl_52_out) then
            if length of gsl_52_out <= gsl_52_limit then
              set gsl_52_sample to gsl_52_out
            else
              set gsl_52_sample to text.slice(gsl_52_out, 0, gsl_52_limit)
            end
          end
          if is_text(gsl_52_out) and gsl_52_cache_valid and gsl_52_cache_limit == gsl_52_limit and gsl_52_sample == gsl_52_cache_raw then
            set gsl_52_label to gsl_52_cache_text
          else
            let gsl_52_scan_cap = max_sanitize_chars_value() + gsl_52_scan_extra
            if is_text(gsl_52_out) then
              let gsl_52_out_n = length of gsl_52_out
              if gsl_52_out_n > max_sanitize_chars_value() then
                let gsl_52_used = gsl_52_out_n
                if gsl_52_used > gsl_52_scan_cap then
                  set gsl_52_used to gsl_52_scan_cap
                end
                let gsl_52_extra_used = gsl_52_used - max_sanitize_chars_value()
                if gsl_52_extra_used > gsl_52_scan_extra then
                  set gsl_52_extra_used to gsl_52_scan_extra
                end
                set gsl_52_scan_extra to gsl_52_scan_extra - gsl_52_extra_used
              end
            end
            let gsl_52_res = sanitize_row_output_capped_with_cap(gsl_52_out, gsl_52_w - gsl_52_mc, gsl_52_limit, gsl_52_scan_cap)
            set gsl_52_label to gsl_52_res.text
            let gsl_52_can_cache = no
            if is_text(gsl_52_out) then
              if length of gsl_52_out <= gsl_52_limit then
                set gsl_52_can_cache to yes
              else
                if is_printable_ascii_text(gsl_52_sample) or is_plain_safe_text(gsl_52_sample) then
                  set gsl_52_can_cache to yes
                end
              end
            end
            if gsl_52_can_cache then
              set gsl_52_cache_valid to yes
              set gsl_52_cache_raw to gsl_52_sample
              set gsl_52_cache_limit to gsl_52_limit
              set gsl_52_cache_text to gsl_52_label
            else
              set gsl_52_cache_valid to no
            end
          end
        end
      end
      let gsl_52_row = tui_row_budgeted(gsl_52_idx, gsl_52_label, gsl_52_s.selected, gsl_52_w, gsl_52_m, gsl_52_mc, gsl_52_budget)
      set gsl_52_rows to push(gsl_52_rows, gsl_52_row.text)
      set gsl_52_idx to gsl_52_idx + 1
      set gsl_52_row_offset to gsl_52_row_offset + 1
    end
    give gsl_52_rows
  end

  public to tui_rows_virtual(state, width, label_fn)
    give tui_rows_virtual_with(state, width, "> ", label_fn)
  end

  public to render_tui_with(items, state, width, marker)
    let gsl_54_rows = tui_rows_with(items, state, width, marker)
    if length of gsl_54_rows == 0 then
      give ""
    end
    give join(gsl_54_rows, "\n")
  end

  public to render_tui(items, state, width)
    give render_tui_with(items, state, width, "> ")
  end

  public to render_tui_virtual_with(state, width, marker, label_fn)
    let gsl_56_rows = tui_rows_virtual_with(state, width, marker, label_fn)
    if length of gsl_56_rows == 0 then
      give ""
    end
    give join(gsl_56_rows, "\n")
  end

  public to render_tui_virtual(state, width, label_fn)
    give render_tui_virtual_with(state, width, "> ", label_fn)
  end

  // ---------------------------------------------------------------------------
  // Framebuffer / WASM command stream
  // ---------------------------------------------------------------------------

  to is_hex_color(gsl_82_value)
    if not (is_text(gsl_82_value)) then
      give no
    end
    let gsl_82_n = length of gsl_82_value
    if gsl_82_n != 4 and gsl_82_n != 7 and gsl_82_n != 9 then
      give no
    end
    if text.slice(gsl_82_value, 0, 1) != "#" then
      give no
    end
    let gsl_82_i = 1
    while gsl_82_i < gsl_82_n
      let gsl_82_b = bytes.from_text(text.slice(gsl_82_value, gsl_82_i, 1))
      if length of gsl_82_b != 1 then
        give no
      end
      let gsl_82_cp = gsl_82_b[0]
      let gsl_82_is_digit = gsl_82_cp >= 48 and gsl_82_cp <= 57
      let gsl_82_is_upper = gsl_82_cp >= 65 and gsl_82_cp <= 70
      let gsl_82_is_lower = gsl_82_cp >= 97 and gsl_82_cp <= 102
      if not (gsl_82_is_digit or gsl_82_is_upper or gsl_82_is_lower) then
        give no
      end
      set gsl_82_i to gsl_82_i + 1
    end
    give yes
  end

  to color_or(gsl_84_value, gsl_84_fallback)
    if is_hex_color(gsl_84_value) then
      give gsl_84_value
    end
    give gsl_84_fallback
  end

  public to sanitize_layout(layout)
    let gsl_59_source = layout
    if not (is_record(gsl_59_source)) then
      set gsl_59_source to {}
    end
    let gsl_59_x = clamp_whole(gsl_59_source.x, 0, 0 - max_coord_value(), max_coord_value())
    let gsl_59_y = clamp_whole(gsl_59_source.y, 0, 0 - max_coord_value(), max_coord_value())
    let gsl_59_width = clamp_whole(gsl_59_source.width, 320, 0, max_frame_width_value())
    let gsl_59_padding = clamp_whole(gsl_59_source.padding, 2, 0, 64)
    let gsl_59_gap = clamp_whole(gsl_59_source.gap, 2, 0, 64)
    let gsl_59_scrollbar_width = clamp_whole(gsl_59_source.scrollbar_width, 6, 0, 64)
    let gsl_59_show_bar = yes
    if not (gsl_59_source.scrollbar is nothing) then
      if gsl_59_source.scrollbar == no then
        set gsl_59_show_bar to no
      end
    end
    let gsl_59_bg = color_or(gsl_59_source.background, "#101418")
    let gsl_59_row_bg = color_or(gsl_59_source.row_background, "#101418")
    let gsl_59_alt_bg = color_or(gsl_59_source.alternate_background, "#161c22")
    let gsl_59_selected_bg = color_or(gsl_59_source.selected_background, "#2b6cb0")
    let gsl_59_fg = color_or(gsl_59_source.text_color, "#e6edf3")
    let gsl_59_selected_fg = color_or(gsl_59_source.selected_text_color, "#ffffff")
    let gsl_59_track_color = color_or(gsl_59_source.scrollbar_track_color, "#222a33")
    let gsl_59_thumb_color = color_or(gsl_59_source.scrollbar_thumb_color, "#4a5568")
    let gsl_59_marker = marker_text(gsl_59_source.marker)
    give {x: gsl_59_x, y: gsl_59_y, width: gsl_59_width, padding: gsl_59_padding, gap: gsl_59_gap, scrollbar_width: gsl_59_scrollbar_width, show_bar: gsl_59_show_bar, bg: gsl_59_bg, row_bg: gsl_59_row_bg, alt_bg: gsl_59_alt_bg, selected_bg: gsl_59_selected_bg, fg: gsl_59_fg, selected_fg: gsl_59_selected_fg, track: gsl_59_track_color, thumb: gsl_59_thumb_color, marker: gsl_59_marker}
  end

  to compute_frame_geometry(gsl_geo_s, gsl_geo_lay)
    let gsl_geo_w = gsl_geo_lay.width
    let gsl_geo_h = gsl_geo_s.height * gsl_geo_s.row_height
    if gsl_geo_h > max_frame_height_value() then
      set gsl_geo_h to max_frame_height_value()
    end
    if gsl_geo_w > 0 then
      let gsl_geo_pixel_cap = floor(max_frame_pixels_value() / gsl_geo_w)
      if gsl_geo_h > gsl_geo_pixel_cap then
        set gsl_geo_h to gsl_geo_pixel_cap
      end
    end
    let gsl_geo_row_h = gsl_geo_s.row_height
    if gsl_geo_s.height > 0 then
      let gsl_geo_fit_row_h = floor(gsl_geo_h / gsl_geo_s.height)
      if gsl_geo_fit_row_h < 1 then
        set gsl_geo_fit_row_h to 1
      end
      if gsl_geo_row_h > gsl_geo_fit_row_h then
        set gsl_geo_row_h to gsl_geo_fit_row_h
      end
    end
    if gsl_geo_row_h > gsl_geo_h then
      set gsl_geo_row_h to gsl_geo_h
    end
    give {width: gsl_geo_w, height: gsl_geo_h, row_height: gsl_geo_row_h}
  end

  public to frame_geometry(state, layout)
    let gsl_geo_s = clamp_state(state)
    let gsl_geo_lay = sanitize_layout(layout)
    give compute_frame_geometry(gsl_geo_s, gsl_geo_lay)
  end

  public to index_at_y_in_layout(state, y, layout)
    let gsl_39_s = clamp_state(state)
    let gsl_39_lay = sanitize_layout(layout)
    let gsl_39_geo = compute_frame_geometry(gsl_39_s, gsl_39_lay)
    if gsl_39_s.total == 0 or gsl_39_s.height == 0 then
      give nothing
    end
    if gsl_39_geo.width <= 0 or gsl_39_geo.height <= 0 or gsl_39_geo.row_height <= 0 then
      give nothing
    end
    if not (is_number(y)) then
      give nothing
    end
    if y != y then
      give nothing
    end
    // Hit testing accepts screen-absolute coordinates matching the frame
    // command stream (which places the frame at layout.x/layout.y).
    let gsl_39_local_y = y - gsl_39_lay.y
    if gsl_39_local_y < 0 or gsl_39_local_y >= gsl_39_geo.height then
      give nothing
    end
    let gsl_39_row = floor(gsl_39_local_y / gsl_39_geo.row_height)
    if gsl_39_row < 0 then
      give nothing
    end
    if gsl_39_row >= gsl_39_s.height then
      set gsl_39_row to gsl_39_s.height - 1
    end
    let gsl_39_idx = gsl_39_s.scroll_top + gsl_39_row
    if gsl_39_idx < 0 or gsl_39_idx >= gsl_39_s.total then
      give nothing
    end
    give gsl_39_idx
  end

  public to index_at_y(state, y)
    give index_at_y_in_layout(state, y, {})
  end

  public to y_for_index_in_layout(state, index, layout)
    let gsl_40_s = clamp_state(state)
    let gsl_40_lay = sanitize_layout(layout)
    let gsl_40_geo = compute_frame_geometry(gsl_40_s, gsl_40_lay)
    if gsl_40_s.total == 0 or gsl_40_s.height == 0 then
      give nothing
    end
    if gsl_40_geo.width <= 0 or gsl_40_geo.height <= 0 or gsl_40_geo.row_height <= 0 then
      give nothing
    end
    if not (is_number(index)) then
      give nothing
    end
    if index != index or index < 0 then
      give nothing
    end
    if index >= gsl_40_s.total then
      give nothing
    end
    let gsl_40_idx = floor(index)
    let gsl_40_row = gsl_40_idx - gsl_40_s.scroll_top
    if gsl_40_row < 0 or gsl_40_row >= gsl_40_s.height then
      give nothing
    end
    // Return the screen-absolute y coordinate produced by build_frame.
    give gsl_40_lay.y + gsl_40_row * gsl_40_geo.row_height
  end

  public to y_for_index(state, index)
    give y_for_index_in_layout(state, index, {})
  end

  to noop_label(index)
    give ""
  end

  to build_frame(target, state, layout, items, use_items, label_fn)
    let gsl_61_s = clamp_state(state)
    let gsl_61_lay = sanitize_layout(layout)
    let gsl_61_geo = compute_frame_geometry(gsl_61_s, gsl_61_lay)
    let gsl_61_frame_w = gsl_61_geo.width
    let gsl_61_frame_h = gsl_61_geo.height
    let gsl_61_rect_h = gsl_61_geo.row_height
    let gsl_61_commands = []
    let gsl_61_window = visible_range(gsl_61_s)
    if gsl_61_frame_w <= 0 or gsl_61_frame_h <= 0 then
      give {target: target, width: gsl_61_frame_w, height: gsl_61_frame_h, total: gsl_61_s.total, visible_count: gsl_61_window.count, commands: gsl_61_commands}
    end
    set gsl_61_commands to push(gsl_61_commands, {op: "fill_rect", x: gsl_61_lay.x, y: gsl_61_lay.y, width: gsl_61_frame_w, height: gsl_61_frame_h, color: gsl_61_lay.bg})
    let gsl_61_sb_w = 0
    if gsl_61_lay.show_bar == yes then
      if gsl_61_s.total > gsl_61_s.height and gsl_61_lay.scrollbar_width > 0 then
        if gsl_61_frame_w > gsl_61_lay.scrollbar_width + gsl_61_lay.gap then
          set gsl_61_sb_w to gsl_61_lay.scrollbar_width
        end
      end
    end
    let gsl_61_gap_w = 0
    if gsl_61_sb_w > 0 then
      set gsl_61_gap_w to gsl_61_lay.gap
    end
    let gsl_61_row_w = gsl_61_frame_w - gsl_61_sb_w - gsl_61_gap_w
    if gsl_61_row_w < 0 then
      set gsl_61_row_w to 0
    end
    let gsl_61_text_w = gsl_61_row_w - gsl_61_lay.padding * 2
    if gsl_61_text_w < 0 then
      set gsl_61_text_w to 0
    end
    set gsl_61_commands to push(gsl_61_commands, {op: "push_clip", x: gsl_61_lay.x, y: gsl_61_lay.y, width: gsl_61_frame_w, height: gsl_61_frame_h})
    let gsl_61_window_render = visible_range(gsl_61_s)
    let gsl_61_available = 0
    if use_items then
      if is_list(items) then
        set gsl_61_available to length of items
      end
    end
    let gsl_61_marker_count = cell_width_of_clean_text(gsl_61_lay.marker)
    let gsl_61_budget = frame_row_char_budget(gsl_61_s.height)
    let gsl_61_budget_remaining = max_frame_text_chars_value()
    let gsl_61_cache_valid = no
    let gsl_61_cache_raw = nothing
    let gsl_61_cache_limit = -1
    let gsl_61_cache_text = ""
    let gsl_61_callable = type_of(label_fn) == "function"
    let gsl_61_scan_extra = max_label_chars_value()
    let gsl_61_i = gsl_61_window_render.start
    while gsl_61_i < gsl_61_window_render.stop
      let gsl_61_clean_label = ""
      let gsl_61_row_budget = gsl_61_budget
      if gsl_61_budget_remaining < gsl_61_row_budget then
        set gsl_61_row_budget to gsl_61_budget_remaining
      end
      if gsl_61_text_w > 0 and gsl_61_row_budget > 0 then
        let gsl_61_limit = label_char_limit(gsl_61_text_w - gsl_61_marker_count)
        if gsl_61_limit > gsl_61_row_budget then
          set gsl_61_limit to gsl_61_row_budget
        end
        if use_items then
          if gsl_61_i < gsl_61_available then
            let gsl_61_raw = items[gsl_61_i]
            let gsl_61_sample = ""
            if is_text(gsl_61_raw) then
              if length of gsl_61_raw <= gsl_61_limit then
                set gsl_61_sample to gsl_61_raw
              else
                set gsl_61_sample to text.slice(gsl_61_raw, 0, gsl_61_limit)
              end
            end
            if is_text(gsl_61_raw) and gsl_61_cache_valid and gsl_61_cache_limit == gsl_61_limit and gsl_61_sample == gsl_61_cache_raw then
              set gsl_61_clean_label to gsl_61_cache_text
            else
              let gsl_61_scan_cap = max_sanitize_chars_value() + gsl_61_scan_extra
              if is_text(gsl_61_raw) then
                let gsl_61_raw_n = length of gsl_61_raw
                if gsl_61_raw_n > max_sanitize_chars_value() then
                  let gsl_61_used = gsl_61_raw_n
                  if gsl_61_used > gsl_61_scan_cap then
                    set gsl_61_used to gsl_61_scan_cap
                  end
                  let gsl_61_extra_used = gsl_61_used - max_sanitize_chars_value()
                  if gsl_61_extra_used > gsl_61_scan_extra then
                    set gsl_61_extra_used to gsl_61_scan_extra
                  end
                  set gsl_61_scan_extra to gsl_61_scan_extra - gsl_61_extra_used
                end
              end
              let gsl_61_res = sanitize_row_value_capped_with_cap(gsl_61_raw, gsl_61_text_w - gsl_61_marker_count, gsl_61_limit, gsl_61_scan_cap)
              set gsl_61_clean_label to gsl_61_res.text
              let gsl_61_can_cache = no
              if is_text(gsl_61_raw) then
                if length of gsl_61_raw <= gsl_61_limit then
                  set gsl_61_can_cache to yes
                else
                  if is_printable_ascii_text(gsl_61_sample) or is_plain_safe_text(gsl_61_sample) then
                    set gsl_61_can_cache to yes
                  end
                end
              end
              if gsl_61_can_cache then
                set gsl_61_cache_valid to yes
                set gsl_61_cache_raw to gsl_61_sample
                set gsl_61_cache_limit to gsl_61_limit
                set gsl_61_cache_text to gsl_61_clean_label
              else
                set gsl_61_cache_valid to no
              end
            end
          end
        else
          if gsl_61_callable then
            let gsl_61_out = nothing
            let gsl_61_failed = no
            try
              set gsl_61_out to label_fn(gsl_61_i)
            catch gsl_61_err
              set gsl_61_failed to yes
            end
            if not gsl_61_failed then
              let gsl_61_sample = ""
              if is_text(gsl_61_out) then
                if length of gsl_61_out <= gsl_61_limit then
                  set gsl_61_sample to gsl_61_out
                else
                  set gsl_61_sample to text.slice(gsl_61_out, 0, gsl_61_limit)
                end
              end
              if is_text(gsl_61_out) and gsl_61_cache_valid and gsl_61_cache_limit == gsl_61_limit and gsl_61_sample == gsl_61_cache_raw then
                set gsl_61_clean_label to gsl_61_cache_text
              else
                let gsl_61_scan_cap = max_sanitize_chars_value() + gsl_61_scan_extra
                if is_text(gsl_61_out) then
                  let gsl_61_out_n = length of gsl_61_out
                  if gsl_61_out_n > max_sanitize_chars_value() then
                    let gsl_61_used = gsl_61_out_n
                    if gsl_61_used > gsl_61_scan_cap then
                      set gsl_61_used to gsl_61_scan_cap
                    end
                    let gsl_61_extra_used = gsl_61_used - max_sanitize_chars_value()
                    if gsl_61_extra_used > gsl_61_scan_extra then
                      set gsl_61_extra_used to gsl_61_scan_extra
                    end
                    set gsl_61_scan_extra to gsl_61_scan_extra - gsl_61_extra_used
                  end
                end
                let gsl_61_res = sanitize_row_output_capped_with_cap(gsl_61_out, gsl_61_text_w - gsl_61_marker_count, gsl_61_limit, gsl_61_scan_cap)
                set gsl_61_clean_label to gsl_61_res.text
                let gsl_61_can_cache = no
                if is_text(gsl_61_out) then
                  if length of gsl_61_out <= gsl_61_limit then
                    set gsl_61_can_cache to yes
                  else
                    if is_printable_ascii_text(gsl_61_sample) or is_plain_safe_text(gsl_61_sample) then
                      set gsl_61_can_cache to yes
                    end
                  end
                end
                if gsl_61_can_cache then
                  set gsl_61_cache_valid to yes
                  set gsl_61_cache_raw to gsl_61_sample
                  set gsl_61_cache_limit to gsl_61_limit
                  set gsl_61_cache_text to gsl_61_clean_label
                else
                  set gsl_61_cache_valid to no
                end
              end
            end
          end
        end
      end
      let gsl_61_is_selected = no
      if is_number(gsl_61_s.selected) then
        if gsl_61_s.selected == gsl_61_i then
          set gsl_61_is_selected to yes
        end
      end
      let gsl_61_row_color = gsl_61_lay.row_bg
      if gsl_61_i % 2 != 0 then
        set gsl_61_row_color to gsl_61_lay.alt_bg
      end
      let gsl_61_text_color = gsl_61_lay.fg
      if gsl_61_is_selected then
        set gsl_61_row_color to gsl_61_lay.selected_bg
        set gsl_61_text_color to gsl_61_lay.selected_fg
      end
      let gsl_61_rel = gsl_61_i - gsl_61_s.scroll_top
      let gsl_61_py = gsl_61_lay.y + gsl_61_rel * gsl_61_rect_h
      let gsl_61_ph = gsl_61_rect_h
      if gsl_61_rel < 0 then
        set gsl_61_ph to 0
      end
      if gsl_61_rel >= gsl_61_s.height then
        set gsl_61_ph to 0
      else
        if gsl_61_rel == gsl_61_s.height - 1 then
          let gsl_61_tail_h = gsl_61_frame_h - gsl_61_rel * gsl_61_rect_h
          if gsl_61_tail_h > 0 then
            set gsl_61_ph to gsl_61_tail_h
          end
        end
        if gsl_61_py + gsl_61_ph > gsl_61_lay.y + gsl_61_frame_h then
          set gsl_61_ph to gsl_61_lay.y + gsl_61_frame_h - gsl_61_py
        end
        if gsl_61_ph < 0 then
          set gsl_61_ph to 0
        end
      end
      if gsl_61_ph > 0 then
        if gsl_61_row_w > 0 then
          set gsl_61_commands to push(gsl_61_commands, {op: "fill_rect", x: gsl_61_lay.x, y: gsl_61_py, width: gsl_61_row_w, height: gsl_61_ph, color: gsl_61_row_color})
        end
        if gsl_61_text_w > 0 and gsl_61_budget_remaining > 0 then
          let gsl_61_row = tui_row_budgeted(gsl_61_i, gsl_61_clean_label, gsl_61_s.selected, gsl_61_text_w, gsl_61_lay.marker, gsl_61_marker_count, gsl_61_row_budget)
          if gsl_61_row.cost > 0 then
            set gsl_61_budget_remaining to gsl_61_budget_remaining - gsl_61_row.cost
            if gsl_61_budget_remaining < 0 then
              set gsl_61_budget_remaining to 0
            end
          end
          if length of gsl_61_row.text > 0 then
            set gsl_61_commands to push(gsl_61_commands, {op: "draw_text", x: gsl_61_lay.x + gsl_61_lay.padding, y: gsl_61_py, width: gsl_61_text_w, height: gsl_61_ph, text: gsl_61_row.text, color: gsl_61_text_color})
          end
        end
      end
      set gsl_61_i to gsl_61_i + 1
    end
    set gsl_61_commands to push(gsl_61_commands, {op: "pop_clip"})
    if gsl_61_sb_w > 0 then
      let gsl_61_bar = scrollbar(gsl_61_s)
      if gsl_61_bar.needed then
        let gsl_61_bar_x = gsl_61_lay.x + gsl_61_frame_w - gsl_61_sb_w
        set gsl_61_commands to push(gsl_61_commands, {op: "fill_rect", x: gsl_61_bar_x, y: gsl_61_lay.y, width: gsl_61_sb_w, height: gsl_61_frame_h, color: gsl_61_lay.track})
        let gsl_61_thumb_h = 1
        if gsl_61_bar.track > 0 then
          set gsl_61_thumb_h to floor((gsl_61_frame_h * gsl_61_bar.thumb_size) / gsl_61_bar.track)
        end
        if gsl_61_thumb_h < 1 then
          set gsl_61_thumb_h to 1
        end
        if gsl_61_thumb_h > gsl_61_frame_h then
          set gsl_61_thumb_h to gsl_61_frame_h
        end
        let gsl_61_travel = gsl_61_frame_h - gsl_61_thumb_h
        let gsl_61_thumb_denom = gsl_61_bar.track - gsl_61_bar.thumb_size
        let gsl_61_thumb_start_px = 0
        if gsl_61_thumb_denom > 0 then
          set gsl_61_thumb_start_px to floor((gsl_61_travel * gsl_61_bar.thumb_start) / gsl_61_thumb_denom)
        end
        if gsl_61_thumb_start_px < 0 then
          set gsl_61_thumb_start_px to 0
        end
        if gsl_61_thumb_start_px > gsl_61_travel then
          set gsl_61_thumb_start_px to gsl_61_travel
        end
        let gsl_61_thumb_y = gsl_61_lay.y + gsl_61_thumb_start_px
        let gsl_61_frame_bottom = gsl_61_lay.y + gsl_61_frame_h
        if gsl_61_thumb_h > gsl_61_frame_h then
          set gsl_61_thumb_h to gsl_61_frame_h
        end
        if gsl_61_thumb_y + gsl_61_thumb_h > gsl_61_frame_bottom then
          set gsl_61_thumb_y to gsl_61_frame_bottom - gsl_61_thumb_h
        end
        if gsl_61_thumb_y < gsl_61_lay.y then
          set gsl_61_thumb_y to gsl_61_lay.y
          set gsl_61_thumb_h to gsl_61_frame_h
        end
        if gsl_61_thumb_h > 0 then
          set gsl_61_commands to push(gsl_61_commands, {op: "fill_rect", x: gsl_61_bar_x, y: gsl_61_thumb_y, width: gsl_61_sb_w, height: gsl_61_thumb_h, color: gsl_61_lay.thumb})
        end
      end
    end
    give {target: target, width: gsl_61_frame_w, height: gsl_61_frame_h, total: gsl_61_s.total, visible_count: gsl_61_window.count, commands: gsl_61_commands}
  end

  public to render_rbos_fb(items, state, layout)
    give build_frame("rbos-fb", state, layout, items, yes, noop_label)
  end

  public to render_rbos_fb_virtual(state, layout, label_fn)
    give build_frame("rbos-fb", state, layout, [], no, label_fn)
  end

  public to render_wasm(items, state, layout)
    give build_frame("wasm", state, layout, items, yes, noop_label)
  end

  public to render_wasm_virtual(state, layout, label_fn)
    give build_frame("wasm", state, layout, [], no, label_fn)
  end

  public to fb_frame(items, state, layout)
    give render_rbos_fb(items, state, layout)
  end

  public to wasm_frame(items, state, layout)
    give render_wasm(items, state, layout)
  end
end
