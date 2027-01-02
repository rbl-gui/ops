import text
import regex

module gui_scroll_list

  constant PLAIN_SAFE_NOT_PATTERN to "[^ -~À-ſЀ-҂Ҋ-ӿぁ-ゖァ-ヺ一-鿿가-힣！-～]"
  constant PLAIN_SAFE_NARROW_NOT_PATTERN to "[^ -~À-ſЀ-҂Ҋ-ӿ]"
  constant PLAIN_SAFE_WIDE_NOT_PATTERN to "[^ぁ-ゖァ-ヺ一-鿿가-힣！-～]"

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

  to max_sanitize_ingress_chars_value()
    give 2000000
  end

  to max_sanitize_scan_chars_value()
    give 524288
  end

  to max_sanitize_stream_chars_value()
    give 20480
  end

  to max_label_chars_value()
    give max_text_width_value() * max_grapheme_cluster_codepoints_value()
  end

  to max_frame_text_chars_value()
    give 262144
  end

  to max_cache_key_chars_value()
    give 64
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

  to max_finite_number()
    give 1.7976931348623157e308
  end

  to is_finite_number(value)
    // Canonical finite-number predicate shared by every external numeric
    // boundary. Catches NaN (self-inequality) and +/-Infinity (range
    // comparisons against the largest finite float) without performing any
    // arithmetic on the untrusted value, so host-supplied non-finite values
    // cannot trap during validation.
    if not (is_number(value)) then
      give no
    end
    if value != value then
      give no
    end
    if value < -1.7976931348623157e308 then
      give no
    end
    if value > max_finite_number() then
      give no
    end
    give yes
  end

  to is_whole_number(value)
    if not (is_number(value)) then
      give no
    end
    if not (is_finite_number(value)) then
      give no
    end
    if value < 0 then
      give no
    end
    if value != floor(value) then
      give no
    end
    give yes
  end

  to strict_whole_limit(value, most)
    if not (is_whole_number(value)) then
      give 0
    end
    if not (is_finite_number(most)) then
      give 0
    end
    if most < 0 then
      give 0
    end
    if value > most then
      give floor(most)
    end
    give floor(value)
  end

  to clamp_bounds_valid(gsl_cb_least, gsl_cb_most)
    if not (is_finite_number(gsl_cb_least)) or not (is_finite_number(gsl_cb_most)) then
      give no
    end
    if gsl_cb_least != floor(gsl_cb_least) or gsl_cb_most != floor(gsl_cb_most) then
      give no
    end
    if gsl_cb_least > gsl_cb_most then
      give no
    end
    give yes
  end

  to clamp_fallback_whole(gsl_cf_value)
    if is_finite_number(gsl_cf_value) then
      give floor(gsl_cf_value)
    end
    give 0
  end

  to clamp_whole_checked(value, fallback, least, most, nonfinite)
    // State/coordinate bounds use the floor lattice (round toward negative
    // infinity) after clamping. Public least/most bounds must be finite whole
    // numbers with least <= most; otherwise fail closed to a whole fallback.
    if not clamp_bounds_valid(least, most) then
      give clamp_fallback_whole(fallback)
    end
    if not (is_number(value)) or nonfinite or not (is_finite_number(value)) then
      let gsl_cw_fb = clamp_fallback_whole(fallback)
      if gsl_cw_fb < least then
        give least
      end
      if gsl_cw_fb > most then
        give most
      end
      give gsl_cw_fb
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

  to pack_state(total, height, scroll_top, selected, overscan, row_height)
    give {total: total, height: height, scroll_top: scroll_top, selected: selected, overscan: overscan, row_height: row_height}
  end

  to clamp_state(state)
    if not (is_record(state)) then
      give pack_state(0, 0, 0, nothing, 0, 1)
    end
    // Read every field defensively: host records may omit fields or throw on
    // access, and a malformed record must normalize to field fallbacks rather
    // than aborting the fail-closed contract.
    let gsl_9_raw_total = nothing
    let gsl_9_raw_height = nothing
    let gsl_9_raw_overscan = nothing
    let gsl_9_raw_row_height = nothing
    let gsl_9_raw_top = nothing
    let gsl_9_raw_selected = nothing
    try
      set gsl_9_raw_total to state.total
    catch gsl_9_total_err
      set gsl_9_raw_total to nothing
    end
    try
      set gsl_9_raw_height to state.height
    catch gsl_9_height_err
      set gsl_9_raw_height to nothing
    end
    try
      set gsl_9_raw_overscan to state.overscan
    catch gsl_9_overscan_err
      set gsl_9_raw_overscan to nothing
    end
    try
      set gsl_9_raw_row_height to state.row_height
    catch gsl_9_row_height_err
      set gsl_9_raw_row_height to nothing
    end
    try
      set gsl_9_raw_top to state.scroll_top
    catch gsl_9_top_err
      set gsl_9_raw_top to nothing
    end
    try
      set gsl_9_raw_selected to state.selected
    catch gsl_9_selected_err
      set gsl_9_raw_selected to nothing
    end
    let gsl_9_total = clamp_whole(gsl_9_raw_total, 0, 0, max_total_value())
    let gsl_9_height = clamp_whole(gsl_9_raw_height, 0, 0, max_height_value())
    let gsl_9_overscan = clamp_whole(gsl_9_raw_overscan, 0, 0, max_overscan_value())
    let gsl_9_row_height = clamp_whole(gsl_9_raw_row_height, 1, 1, max_row_height_value())
    let gsl_9_max_top = gsl_9_total - gsl_9_height
    if gsl_9_max_top < 0 then
      set gsl_9_max_top to 0
    end
    let gsl_9_top = clamp_whole(gsl_9_raw_top, 0, 0, gsl_9_max_top)
    let gsl_9_selected = nothing
    if gsl_9_total > 0 then
      if is_finite_number(gsl_9_raw_selected) then
        set gsl_9_selected to clamp_whole(gsl_9_raw_selected, 0, 0, gsl_9_total - 1)
      end
    end
    give pack_state(gsl_9_total, gsl_9_height, gsl_9_top, gsl_9_selected, gsl_9_overscan, gsl_9_row_height)
  end

  to new_viewport(total, height)
    give clamp_state(pack_state(total, height, 0, nothing, 0, 1))
  end

  to max_scroll(state)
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

  to scroll_to(state, top)
    let gsl_12_s = clamp_state(state)
    let gsl_12_limit = gsl_12_s.total - gsl_12_s.height
    if gsl_12_limit < 0 then
      set gsl_12_limit to 0
    end
    let gsl_12_new_top = clamp_whole(top, gsl_12_s.scroll_top, 0, gsl_12_limit)
    give pack_state(gsl_12_s.total, gsl_12_s.height, gsl_12_new_top, gsl_12_s.selected, gsl_12_s.overscan, gsl_12_s.row_height)
  end

  to scroll_to_item(state, index)
    let gsl_sti_s = clamp_state(state)
    if not (is_finite_number(index)) then
      give scroll_to(gsl_sti_s, gsl_sti_s.scroll_top)
    end
    let gsl_sti_idx = clamp_whole(index, 0, 0, max_total_value())
    // scroll_top is measured in item rows, not pixels; row_height only
    // affects geometry/hit-testing. Let scroll_to clamp the row offset.
    give scroll_to(gsl_sti_s, gsl_sti_idx)
  end

  to clamp_step_checked(gsl_83_value, gsl_83_fallback, gsl_83_least, gsl_83_most, gsl_83_nonfinite)
    // Relative scroll/selection deltas truncate fractional parts toward zero
    // after clamping. Public least/most bounds must be finite whole numbers
    // with least <= most; invalid bounds fail closed to a whole fallback.
    if not clamp_bounds_valid(gsl_83_least, gsl_83_most) then
      give clamp_fallback_whole(gsl_83_fallback)
    end
    if not (is_number(gsl_83_value)) or gsl_83_nonfinite or not (is_finite_number(gsl_83_value)) then
      let gsl_cs_fb = clamp_fallback_whole(gsl_83_fallback)
      if gsl_cs_fb < gsl_83_least then
        give gsl_83_least
      end
      if gsl_cs_fb > gsl_83_most then
        give gsl_83_most
      end
      give gsl_cs_fb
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

  to scroll_by(state, delta)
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

  to page_down(state)
    let gsl_15_s = clamp_state(state)
    give scroll_by(gsl_15_s, gsl_15_s.height)
  end

  to page_up(state)
    let gsl_16_s = clamp_state(state)
    give scroll_by(gsl_16_s, 0 - gsl_16_s.height)
  end

  to scroll_home(state)
    give scroll_to(state, 0)
  end

  to scroll_to_end(state)
    let gsl_18_s = clamp_state(state)
    let gsl_18_limit = gsl_18_s.total - gsl_18_s.height
    if gsl_18_limit < 0 then
      set gsl_18_limit to 0
    end
    give scroll_to(gsl_18_s, gsl_18_limit)
  end

  to with_total(state, total)
    let gsl_19_s = clamp_state(state)
    let gsl_19_next_total = clamp_whole(total, gsl_19_s.total, 0, max_total_value())
    give clamp_state(pack_state(gsl_19_next_total, gsl_19_s.height, gsl_19_s.scroll_top, gsl_19_s.selected, gsl_19_s.overscan, gsl_19_s.row_height))
  end

  to with_height(state, height)
    let gsl_20_s = clamp_state(state)
    let gsl_20_next_height = clamp_whole(height, gsl_20_s.height, 0, max_height_value())
    give clamp_state(pack_state(gsl_20_s.total, gsl_20_next_height, gsl_20_s.scroll_top, gsl_20_s.selected, gsl_20_s.overscan, gsl_20_s.row_height))
  end

  to resize(state, height)
    give with_height(state, height)
  end

  to with_overscan(state, overscan)
    let gsl_22_s = clamp_state(state)
    let gsl_22_next_overscan = clamp_whole(overscan, gsl_22_s.overscan, 0, max_overscan_value())
    give clamp_state(pack_state(gsl_22_s.total, gsl_22_s.height, gsl_22_s.scroll_top, gsl_22_s.selected, gsl_22_next_overscan, gsl_22_s.row_height))
  end

  to with_row_height(state, row_height)
    let gsl_23_s = clamp_state(state)
    let gsl_23_next_row_height = clamp_whole(row_height, gsl_23_s.row_height, 1, max_row_height_value())
    give clamp_state(pack_state(gsl_23_s.total, gsl_23_s.height, gsl_23_s.scroll_top, gsl_23_s.selected, gsl_23_s.overscan, gsl_23_next_row_height))
  end

  // ---------------------------------------------------------------------------
  // O(1) viewport windows
  // ---------------------------------------------------------------------------

  to visible_range(state)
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

  to render_range(state)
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

  to visible_indices(state)
    let gsl_26_window = visible_range(state)
    let gsl_26_out = []
    let gsl_26_i = gsl_26_window.start
    while gsl_26_i < gsl_26_window.stop
      set gsl_26_out to push(gsl_26_out, gsl_26_i)
      set gsl_26_i to gsl_26_i + 1
    end
    give gsl_26_out
  end

  to render_indices(state)
    let gsl_27_window = render_range(state)
    let gsl_27_out = []
    let gsl_27_i = gsl_27_window.start
    while gsl_27_i < gsl_27_window.stop
      set gsl_27_out to push(gsl_27_out, gsl_27_i)
      set gsl_27_i to gsl_27_i + 1
    end
    give gsl_27_out
  end

  to item_at(items, index)
    if not (is_list(items)) then
      give {found: no, value: nothing}
    end
    if not (is_finite_number(index)) then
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

  to item_or(items, index, fallback)
    let gsl_29_result = item_at(items, index)
    if gsl_29_result.found then
      give gsl_29_result.value
    end
    give fallback
  end

  to visible_items(items, state)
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

  to render_items(items, state)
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

  to select(state, index)
    let gsl_32_s = clamp_state(state)
    if gsl_32_s.total == 0 then
      give pack_state(gsl_32_s.total, gsl_32_s.height, gsl_32_s.scroll_top, nothing, gsl_32_s.overscan, gsl_32_s.row_height)
    end
    if not (is_finite_number(index)) then
      give pack_state(gsl_32_s.total, gsl_32_s.height, gsl_32_s.scroll_top, nothing, gsl_32_s.overscan, gsl_32_s.row_height)
    end
    let gsl_32_idx = clamp_whole(index, 0, 0, gsl_32_s.total - 1)
    give pack_state(gsl_32_s.total, gsl_32_s.height, gsl_32_s.scroll_top, gsl_32_idx, gsl_32_s.overscan, gsl_32_s.row_height)
  end

  to reveal(state, index)
    let gsl_33_s = clamp_state(state)
    if gsl_33_s.total == 0 or gsl_33_s.height == 0 then
      give gsl_33_s
    end
    if not (is_finite_number(index)) then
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

  to select_and_reveal(state, index)
    let gsl_34_next = select(state, index)
    if gsl_34_next.selected is nothing then
      give gsl_34_next
    end
    give reveal(gsl_34_next, gsl_34_next.selected)
  end

  to select_next(state)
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

  to select_prev(state)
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

  to move_selection(state, delta)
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

  to scrollbar(state)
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
      give is_finite_number(gsl_41_v)
    end
    if type_of(gsl_41_v) == "yes/no" then
      give yes
    end
    give no
  end

  to bounded_text_length(gsl_42t_value, gsl_42t_cap)
    if not (is_text(gsl_42t_value)) then
      give 0
    end
    if not (is_finite_number(gsl_42t_cap)) then
      give 0
    end
    if gsl_42t_cap < 0 or gsl_42t_cap != floor(gsl_42t_cap) then
      give 0
    end
    let gsl_42t_lim = floor(gsl_42t_cap)
    if gsl_42t_lim > max_sanitize_ingress_chars_value() then
      set gsl_42t_lim to max_sanitize_ingress_chars_value()
    end
    let gsl_42t_len = length of gsl_42t_value
    if gsl_42t_len > gsl_42t_lim then
      give gsl_42t_lim + 1
    end
    give gsl_42t_len
  end

  to scalar_text_size(gsl_42_v)
    // Single canonical scalar cost: exact character count in list
    // serialization (probed up to max_container_chars_value()+1 so untrusted
    // multi-megabyte values never force a full scan).
    give scalar_serialized_size(gsl_42_v)
  end

  to scalar_serialized_size(gsl_ss_v)
    // Exact character cost of one scalar inside Redblue's list serialization
    // (`[a, b]`: 2 brackets, 2 chars per separator, no quoting/escaping).
    let gsl_ss_cap = max_container_chars_value()
    if gsl_ss_v is nothing then
      give 7
    end
    if is_text(gsl_ss_v) then
      give bounded_text_length(gsl_ss_v, gsl_ss_cap)
    end
    if is_number(gsl_ss_v) then
      if not (is_finite_number(gsl_ss_v)) then
        give gsl_ss_cap + 1
      end
      let gsl_ss_text = ""
      try
        set gsl_ss_text to to_text(gsl_ss_v)
      catch gsl_ss_err
        give gsl_ss_cap + 1
      end
      give bounded_text_length(gsl_ss_text, gsl_ss_cap)
    end
    if type_of(gsl_ss_v) == "yes/no" then
      if gsl_ss_v then
        give 3
      end
      give 2
    end
    give gsl_ss_cap + 1
  end

  to scalar_items_within(gsl_44_items, gsl_44_budget)
    if not (is_list(gsl_44_items)) then
      give no
    end
    if not (is_finite_number(gsl_44_budget)) then
      give no
    end
    if gsl_44_budget < 0 then
      give no
    end
    let gsl_44_count = length of gsl_44_items
    if gsl_44_count > max_container_items_value() then
      give no
    end
    // Budget the serialized representation: "[" + items joined by ", " + "]".
    let gsl_44_total = 2
    if gsl_44_count > 0 then
      set gsl_44_total to 2 + 2 * (gsl_44_count - 1)
    end
    if gsl_44_total > gsl_44_budget then
      give no
    end
    let gsl_44_i = 0
    while gsl_44_i < gsl_44_count
      let gsl_44_v = gsl_44_items[gsl_44_i]
      if not (is_scalar_text_value(gsl_44_v)) then
        give no
      end
      let gsl_44_size = scalar_serialized_size(gsl_44_v)
      if gsl_44_size > max_container_chars_value() then
        give no
      end
      set gsl_44_total to gsl_44_total + gsl_44_size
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

  to record_quarantine_policy()
    // Machine-readable policy descriptor mirrored by the ledger row in
    // docs/ledger/gui_scroll_list.md and verified by quarantine tests.
    give {quarantined: yes, ledger_id: "gui-018-record-field-count", status: "BLOCKED_BY_CORE", ledger_file: "docs/ledger/gui_scroll_list.md", coerced_text: "", max_items: 0}
  end

  to coerce_text_limited(gsl_46_v, gsl_46_limit)
    let gsl_46_lim = strict_whole_limit(gsl_46_limit, max_label_chars_value())
    if gsl_46_lim <= 0 then
      give ""
    end
    if gsl_46_v is nothing then
      give ""
    end
    if is_text(gsl_46_v) then
      // Probe only one character past the caller's limit first; never copy a
      // multi-megabyte prefix just to decide truncation. `length of` is a
      // metadata query, so the ingress ceiling can still fail closed cheaply.
      let gsl_46_tlen = bounded_text_length(gsl_46_v, gsl_46_lim + 1)
      if gsl_46_tlen <= gsl_46_lim then
        give gsl_46_v
      end
      if length of gsl_46_v > max_sanitize_ingress_chars_value() then
        give ""
      end
      give grapheme_safe_prefix(gsl_46_v, gsl_46_lim)
    end
    if is_number(gsl_46_v) then
      if not (is_finite_number(gsl_46_v)) then
        give ""
      end
      let gsl_46_num = ""
      try
        set gsl_46_num to to_text(gsl_46_v)
      catch gsl_46_nerr
        give ""
      end
      if length of gsl_46_num > gsl_46_lim then
        give text.slice(gsl_46_num, 0, gsl_46_lim)
      end
      give gsl_46_num
    end
    if type_of(gsl_46_v) == "yes/no" then
      let gsl_46_bool = ""
      try
        set gsl_46_bool to to_text(gsl_46_v)
      catch gsl_46_berr
        give ""
      end
      if length of gsl_46_bool > gsl_46_lim then
        give text.slice(gsl_46_bool, 0, gsl_46_lim)
      end
      give gsl_46_bool
    end
    if is_simple_container(gsl_46_v) then
      let gsl_46_rep = ""
      try
        set gsl_46_rep to to_text(gsl_46_v)
      catch gsl_46_cerr
        give ""
      end
      // Defense in depth: the serialized container itself must fit the
      // container budget regardless of a larger caller label limit.
      if length of gsl_46_rep > max_container_chars_value() then
        give ""
      end
      if length of gsl_46_rep > gsl_46_lim then
        give grapheme_safe_prefix(gsl_46_rep, gsl_46_lim)
      end
      give gsl_46_rep
    end
    give ""
  end

  to utf8_byte_value(gsl_ub_b, gsl_ub_i, gsl_ub_n)
    if gsl_ub_i < 0 or gsl_ub_i >= gsl_ub_n then
      give -1
    end
    let gsl_ub_v = gsl_ub_b[gsl_ub_i]
    if not (is_number(gsl_ub_v)) then
      give -1
    end
    if not (is_finite_number(gsl_ub_v)) then
      give -1
    end
    if gsl_ub_v < 0 or gsl_ub_v > 255 then
      give -1
    end
    if gsl_ub_v != floor(gsl_ub_v) then
      give -1
    end
    give floor(gsl_ub_v)
  end

  to utf8_char_step(gsl_70b_b, gsl_70b_n, gsl_70b_i)
    if not (is_list(gsl_70b_b)) then
      give 0
    end
    if not (is_finite_number(gsl_70b_n)) then
      give 0
    end
    if gsl_70b_n < 0 or gsl_70b_n != floor(gsl_70b_n) then
      give 0
    end
    if not (is_finite_number(gsl_70b_i)) then
      give 0
    end
    if gsl_70b_i < 0 or gsl_70b_i != floor(gsl_70b_i) then
      give 0
    end
    let gsl_70b_lim = floor(gsl_70b_n)
    let gsl_70b_idx = floor(gsl_70b_i)
    let gsl_70b_blen = length of gsl_70b_b
    if gsl_70b_lim > gsl_70b_blen then
      set gsl_70b_lim to gsl_70b_blen
    end
    if gsl_70b_idx >= gsl_70b_lim then
      give 0
    end
    let gsl_70b_b0 = utf8_byte_value(gsl_70b_b, gsl_70b_idx, gsl_70b_lim)
    if gsl_70b_b0 < 0 then
      give 0
    end
    if gsl_70b_b0 >= 0 and gsl_70b_b0 < 128 then
      give 1
    end
    if gsl_70b_b0 >= 194 and gsl_70b_b0 <= 223 then
      let gsl_70b_c1 = utf8_byte_value(gsl_70b_b, gsl_70b_idx + 1, gsl_70b_lim)
      if gsl_70b_c1 < 128 or gsl_70b_c1 > 191 then
        give 0
      end
      give 2
    end
    if gsl_70b_b0 >= 224 and gsl_70b_b0 <= 239 then
      let gsl_70b_c1 = utf8_byte_value(gsl_70b_b, gsl_70b_idx + 1, gsl_70b_lim)
      let gsl_70b_c2 = utf8_byte_value(gsl_70b_b, gsl_70b_idx + 2, gsl_70b_lim)
      if gsl_70b_c1 < 0 or gsl_70b_c2 < 128 or gsl_70b_c2 > 191 then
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
      let gsl_70b_c1 = utf8_byte_value(gsl_70b_b, gsl_70b_idx + 1, gsl_70b_lim)
      let gsl_70b_c2 = utf8_byte_value(gsl_70b_b, gsl_70b_idx + 2, gsl_70b_lim)
      let gsl_70b_c3 = utf8_byte_value(gsl_70b_b, gsl_70b_idx + 3, gsl_70b_lim)
      if gsl_70b_c1 < 0 or gsl_70b_c2 < 128 or gsl_70b_c2 > 191 or gsl_70b_c3 < 128 or gsl_70b_c3 > 191 then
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

  to utf8_decode_fast(gsl_udf_b, gsl_udf_n, gsl_udf_i)
    // Public UTF-8 decoder for byte lists produced by bytes.from_text or
    // validated by clean_utf8_bytes_limited. Validates every boundary at entry
    // (list type, finite whole indexes, per-byte numeric range) and returns
    // {cp: -1, step: 0} on malformed input without ever indexing out of bounds
    // or allocating slices.
    if not (is_list(gsl_udf_b)) then
      give {cp: -1, step: 0}
    end
    if not (is_finite_number(gsl_udf_n)) then
      give {cp: -1, step: 0}
    end
    if gsl_udf_n < 0 or gsl_udf_n != floor(gsl_udf_n) then
      give {cp: -1, step: 0}
    end
    if not (is_finite_number(gsl_udf_i)) then
      give {cp: -1, step: 0}
    end
    if gsl_udf_i < 0 or gsl_udf_i != floor(gsl_udf_i) then
      give {cp: -1, step: 0}
    end
    let gsl_udf_blen = length of gsl_udf_b
    let gsl_udf_lim = floor(gsl_udf_n)
    if gsl_udf_lim > gsl_udf_blen then
      set gsl_udf_lim to gsl_udf_blen
    end
    let gsl_udf_idx = floor(gsl_udf_i)
    if gsl_udf_idx >= gsl_udf_lim then
      give {cp: -1, step: 0}
    end
    let gsl_udf_b0 = utf8_byte_value(gsl_udf_b, gsl_udf_idx, gsl_udf_lim)
    if gsl_udf_b0 < 0 then
      give {cp: -1, step: 0}
    end
    if gsl_udf_b0 < 128 then
      give {cp: gsl_udf_b0, step: 1}
    end
    if gsl_udf_b0 >= 194 and gsl_udf_b0 <= 223 then
      if gsl_udf_idx + 1 >= gsl_udf_lim then
        give {cp: -1, step: 0}
      end
      let gsl_udf_b1 = utf8_byte_value(gsl_udf_b, gsl_udf_idx + 1, gsl_udf_lim)
      if gsl_udf_b1 < 128 or gsl_udf_b1 > 191 then
        give {cp: -1, step: 0}
      end
      give {cp: (gsl_udf_b0 - 192) * 64 + (gsl_udf_b1 - 128), step: 2}
    end
    if gsl_udf_b0 >= 224 and gsl_udf_b0 <= 239 then
      if gsl_udf_idx + 2 >= gsl_udf_lim then
        give {cp: -1, step: 0}
      end
      let gsl_udf_b1 = utf8_byte_value(gsl_udf_b, gsl_udf_idx + 1, gsl_udf_lim)
      let gsl_udf_b2 = utf8_byte_value(gsl_udf_b, gsl_udf_idx + 2, gsl_udf_lim)
      if gsl_udf_b1 < 128 or gsl_udf_b1 > 191 or gsl_udf_b2 < 128 or gsl_udf_b2 > 191 then
        give {cp: -1, step: 0}
      end
      if gsl_udf_b0 == 224 and gsl_udf_b1 < 160 then
        give {cp: -1, step: 0}
      end
      if gsl_udf_b0 == 237 and gsl_udf_b1 > 159 then
        give {cp: -1, step: 0}
      end
      give {cp: (gsl_udf_b0 - 224) * 4096 + (gsl_udf_b1 - 128) * 64 + (gsl_udf_b2 - 128), step: 3}
    end
    if gsl_udf_b0 >= 240 and gsl_udf_b0 <= 244 then
      if gsl_udf_idx + 3 >= gsl_udf_lim then
        give {cp: -1, step: 0}
      end
      let gsl_udf_b1 = utf8_byte_value(gsl_udf_b, gsl_udf_idx + 1, gsl_udf_lim)
      let gsl_udf_b2 = utf8_byte_value(gsl_udf_b, gsl_udf_idx + 2, gsl_udf_lim)
      let gsl_udf_b3 = utf8_byte_value(gsl_udf_b, gsl_udf_idx + 3, gsl_udf_lim)
      if gsl_udf_b1 < 128 or gsl_udf_b1 > 191 or gsl_udf_b2 < 128 or gsl_udf_b2 > 191 or gsl_udf_b3 < 128 or gsl_udf_b3 > 191 then
        give {cp: -1, step: 0}
      end
      if gsl_udf_b0 == 240 and gsl_udf_b1 < 144 then
        give {cp: -1, step: 0}
      end
      if gsl_udf_b0 == 244 and gsl_udf_b1 > 143 then
        give {cp: -1, step: 0}
      end
      give {cp: (gsl_udf_b0 - 240) * 262144 + (gsl_udf_b1 - 128) * 4096 + (gsl_udf_b2 - 128) * 64 + (gsl_udf_b3 - 128), step: 4}
    end
    give {cp: -1, step: 0}
  end

  to repair_utf8_bytes_limited(gsl_70c_b, gsl_70c_max)
    if not (is_list(gsl_70c_b)) then
      give ""
    end
    if not (is_finite_number(gsl_70c_max)) then
      give ""
    end
    if gsl_70c_max < 0 or gsl_70c_max != floor(gsl_70c_max) then
      give ""
    end
    let gsl_70c_cap = floor(gsl_70c_max)
    let gsl_70c_safe_cap = max_label_chars_value() * 4
    if gsl_70c_cap > gsl_70c_safe_cap then
      set gsl_70c_cap to gsl_70c_safe_cap
    end
    let gsl_70c_n = length of gsl_70c_b
    if gsl_70c_n > gsl_70c_cap then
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
      let gsl_70c_step = 1
      if gsl_70c_b[gsl_70c_i] >= 128 then
        let gsl_70c_dec = utf8_decode_fast(gsl_70c_b, gsl_70c_n, gsl_70c_i)
        set gsl_70c_step to gsl_70c_dec.step
      end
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

  to repair_utf8_text(gsl_70c_s)
    if not (is_text(gsl_70c_s)) then
      give ""
    end
    let gsl_70c_src = gsl_70c_s
    let gsl_70c_chars_cap = max_label_chars_value()
    if length of gsl_70c_src > gsl_70c_chars_cap then
      set gsl_70c_src to grapheme_safe_prefix(gsl_70c_src, gsl_70c_chars_cap)
    end
    let gsl_70c_buf = bytes.from_text(gsl_70c_src)
    let gsl_70c_n = length of gsl_70c_buf
    let gsl_70c_limit = max_label_chars_value() * 4
    if gsl_70c_n > gsl_70c_limit then
      give ""
    end
    // Text values are already valid UTF-8; validate once in place and return
    // the original string when clean instead of round-tripping bytes -> text.
    let gsl_70c_i = 0
    let gsl_70c_valid = yes
    while gsl_70c_i < gsl_70c_n
      let gsl_70c_b0 = gsl_70c_buf[gsl_70c_i]
      if gsl_70c_b0 >= 0 and gsl_70c_b0 < 128 then
        set gsl_70c_i to gsl_70c_i + 1
      else
        if gsl_70c_b0 >= 194 and gsl_70c_b0 <= 223 then
          if gsl_70c_i + 1 >= gsl_70c_n then
            set gsl_70c_valid to no
            break
          end
          let gsl_70c_c1 = gsl_70c_buf[gsl_70c_i + 1]
          if gsl_70c_c1 < 128 or gsl_70c_c1 > 191 then
            set gsl_70c_valid to no
            break
          end
          set gsl_70c_i to gsl_70c_i + 2
        else
          if gsl_70c_b0 >= 224 and gsl_70c_b0 <= 239 then
            if gsl_70c_i + 2 >= gsl_70c_n then
              set gsl_70c_valid to no
              break
            end
            let gsl_70c_c1 = gsl_70c_buf[gsl_70c_i + 1]
            let gsl_70c_c2 = gsl_70c_buf[gsl_70c_i + 2]
            if gsl_70c_c1 < 128 or gsl_70c_c1 > 191 or gsl_70c_c2 < 128 or gsl_70c_c2 > 191 then
              set gsl_70c_valid to no
              break
            end
            if (gsl_70c_b0 == 224 and gsl_70c_c1 < 160) or (gsl_70c_b0 == 237 and gsl_70c_c1 > 159) then
              set gsl_70c_valid to no
              break
            end
            set gsl_70c_i to gsl_70c_i + 3
          else
            if gsl_70c_b0 >= 240 and gsl_70c_b0 <= 244 then
              if gsl_70c_i + 3 >= gsl_70c_n then
                set gsl_70c_valid to no
                break
              end
              let gsl_70c_c1 = gsl_70c_buf[gsl_70c_i + 1]
              let gsl_70c_c2 = gsl_70c_buf[gsl_70c_i + 2]
              let gsl_70c_c3 = gsl_70c_buf[gsl_70c_i + 3]
              if gsl_70c_c1 < 128 or gsl_70c_c1 > 191 or gsl_70c_c2 < 128 or gsl_70c_c2 > 191 or gsl_70c_c3 < 128 or gsl_70c_c3 > 191 then
                set gsl_70c_valid to no
                break
              end
              if (gsl_70c_b0 == 240 and gsl_70c_c1 < 144) or (gsl_70c_b0 == 244 and gsl_70c_c1 > 143) then
                set gsl_70c_valid to no
                break
              end
              set gsl_70c_i to gsl_70c_i + 4
            else
              set gsl_70c_valid to no
              break
            end
          end
        end
      end
    end
    if gsl_70c_valid then
      give gsl_70c_src
    end
    let gsl_70c_repaired = repair_utf8_bytes_limited(gsl_70c_buf, gsl_70c_limit)
    give gsl_70c_repaired
  end

  to clean_utf8_text(gsl_70c_s)
    give sanitize_line(repair_utf8_text(gsl_70c_s))
  end

  to clean_utf8_bytes_limited(gsl_70c_b, gsl_70c_max)
    let gsl_70c_repaired = repair_utf8_bytes_limited(gsl_70c_b, gsl_70c_max)
    give sanitize_line(gsl_70c_repaired)
  end

  to codepoint_from_bytes(gsl_70b_b, gsl_70b_i, gsl_70b_step)
    if not (is_list(gsl_70b_b)) then
      give -1
    end
    if not (is_finite_number(gsl_70b_i)) then
      give -1
    end
    if gsl_70b_i < 0 or gsl_70b_i != floor(gsl_70b_i) then
      give -1
    end
    if not (is_finite_number(gsl_70b_step)) then
      give -1
    end
    if gsl_70b_step < 1 or gsl_70b_step > 4 or gsl_70b_step != floor(gsl_70b_step) then
      give -1
    end
    let gsl_70b_idx = floor(gsl_70b_i)
    let gsl_70b_st = floor(gsl_70b_step)
    let gsl_70b_n = length of gsl_70b_b
    if gsl_70b_idx + gsl_70b_st > gsl_70b_n then
      give -1
    end
    let gsl_70b_b0 = utf8_byte_value(gsl_70b_b, gsl_70b_idx, gsl_70b_n)
    if gsl_70b_b0 < 0 then
      give -1
    end
    if gsl_70b_st == 1 then
      if gsl_70b_b0 > 127 then
        give -1
      end
      give gsl_70b_b0
    end
    let gsl_70b_c1 = utf8_byte_value(gsl_70b_b, gsl_70b_idx + 1, gsl_70b_n)
    if gsl_70b_st == 2 then
      if gsl_70b_b0 < 194 or gsl_70b_b0 > 223 or gsl_70b_c1 < 128 or gsl_70b_c1 > 191 then
        give -1
      end
      give (gsl_70b_b0 - 192) * 64 + (gsl_70b_c1 - 128)
    end
    let gsl_70b_c2 = utf8_byte_value(gsl_70b_b, gsl_70b_idx + 2, gsl_70b_n)
    if gsl_70b_st == 3 then
      if gsl_70b_b0 < 224 or gsl_70b_b0 > 239 or gsl_70b_c1 < 128 or gsl_70b_c1 > 191 or gsl_70b_c2 < 128 or gsl_70b_c2 > 191 then
        give -1
      end
      if gsl_70b_b0 == 224 and gsl_70b_c1 < 160 then
        give -1
      end
      if gsl_70b_b0 == 237 and gsl_70b_c1 > 159 then
        give -1
      end
      give (gsl_70b_b0 - 224) * 4096 + (gsl_70b_c1 - 128) * 64 + (gsl_70b_c2 - 128)
    end
    let gsl_70b_c3 = utf8_byte_value(gsl_70b_b, gsl_70b_idx + 3, gsl_70b_n)
    if gsl_70b_b0 < 240 or gsl_70b_b0 > 244 or gsl_70b_c1 < 128 or gsl_70b_c1 > 191 or gsl_70b_c2 < 128 or gsl_70b_c2 > 191 or gsl_70b_c3 < 128 or gsl_70b_c3 > 191 then
      give -1
    end
    if gsl_70b_b0 == 240 and gsl_70b_c1 < 144 then
      give -1
    end
    if gsl_70b_b0 == 244 and gsl_70b_c1 > 143 then
      give -1
    end
    give (gsl_70b_b0 - 240) * 262144 + (gsl_70b_c1 - 128) * 4096 + (gsl_70b_c2 - 128) * 64 + (gsl_70b_c3 - 128)
  end

  to codepoint_from_char(gsl_70_ch)
    if not (is_text(gsl_70_ch)) then
      give -1
    end
    // Reject oversized inputs with a bounded slice probe before allocating
    // any byte list; a single codepoint is at most one character.
    if bounded_text_length(gsl_70_ch, 1) > 1 then
      give -1
    end
    let gsl_70_b = bytes.from_text(gsl_70_ch)
    let gsl_70_n = length of gsl_70_b
    if gsl_70_n == 0 then
      give -1
    end
    if gsl_70_n > 4 then
      give -1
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
    let gsl_86_cap = max_sanitize_ingress_chars_value()
    let gsl_86_len = bounded_text_length(gsl_86_s, gsl_86_cap)
    if gsl_86_len > gsl_86_cap then
      give no
    end
    // Bounded 65536-character chunks keep memory O(chunk) and never allocate
    // a full-input byte list; one native class scan per chunk classifies all
    // bytes outside printable ASCII (32..126) in a single pass.
    let gsl_86_off = 0
    while gsl_86_off < gsl_86_len
      let gsl_86_take = gsl_86_len - gsl_86_off
      if gsl_86_take > 65536 then
        set gsl_86_take to 65536
      end
      let gsl_86_part = text.slice(gsl_86_s, gsl_86_off, gsl_86_take)
      if regex.is_match(gsl_86_part, "[^ -~]") then
        give no
      end
      set gsl_86_off to gsl_86_off + gsl_86_take
    end
    give yes
  end

  to is_denied_default_ignorable_codepoint(gsl_di_cp)
    if not (is_finite_number(gsl_di_cp)) then
      give no
    end
    if gsl_di_cp != floor(gsl_di_cp) then
      give no
    end
    if gsl_di_cp < 0 or gsl_di_cp > 1114111 then
      give no
    end
    if gsl_di_cp < 4447 then
      if gsl_di_cp == 173 or gsl_di_cp == 847 or gsl_di_cp == 1564 then
        give yes
      end
      give no
    end
    if gsl_di_cp <= 4448 then
      give yes
    end
    if gsl_di_cp < 6068 then
      give no
    end
    if gsl_di_cp <= 6069 then
      give yes
    end
    if gsl_di_cp < 6155 then
      give no
    end
    if gsl_di_cp <= 6159 then
      give yes
    end
    if gsl_di_cp < 8203 then
      give no
    end
    if gsl_di_cp <= 8204 then
      give yes
    end
    if gsl_di_cp < 8206 then
      give no
    end
    if gsl_di_cp <= 8207 then
      give yes
    end
    if gsl_di_cp < 8234 then
      give no
    end
    if gsl_di_cp <= 8238 then
      give yes
    end
    if gsl_di_cp < 8288 then
      give no
    end
    if gsl_di_cp <= 8303 then
      give yes
    end
    if gsl_di_cp < 12644 then
      give no
    end
    if gsl_di_cp == 12644 then
      give yes
    end
    if gsl_di_cp < 65279 then
      give no
    end
    if gsl_di_cp == 65279 then
      give yes
    end
    if gsl_di_cp < 65440 then
      give no
    end
    if gsl_di_cp == 65440 then
      give yes
    end
    if gsl_di_cp < 65520 then
      give no
    end
    if gsl_di_cp <= 65528 then
      give yes
    end
    if gsl_di_cp < 113824 then
      give no
    end
    if gsl_di_cp <= 113827 then
      give yes
    end
    if gsl_di_cp < 119155 then
      give no
    end
    if gsl_di_cp <= 119162 then
      give yes
    end
    if gsl_di_cp < 917504 then
      give no
    end
    if gsl_di_cp <= 921599 then
      give yes
    end
    give no
  end

  // Unicode noncharacters: the contiguous FDD0..FDEF block plus the last two
  // codepoints of every plane (xxxxFFFE / xxxxFFFF) through U+10FFFF.
  to is_noncharacter_codepoint(gsl_nc_cp)
    if not (is_finite_number(gsl_nc_cp)) then
      give no
    end
    if gsl_nc_cp != floor(gsl_nc_cp) then
      give no
    end
    if gsl_nc_cp < 0 or gsl_nc_cp > 1114111 then
      give no
    end
    if gsl_nc_cp >= 64976 and gsl_nc_cp <= 65007 then
      give yes
    end
    if gsl_nc_cp < 65534 then
      give no
    end
    if gsl_nc_cp % 65536 >= 65534 then
      give yes
    end
    give no
  end

  to is_forbidden_codepoint(gsl_71_cp)
    // Validate integer/finite/range before every range fast path so malformed
    // fractional or non-finite codepoints always fail closed.
    if not (is_finite_number(gsl_71_cp)) then
      give yes
    end
    if gsl_71_cp != floor(gsl_71_cp) then
      give yes
    end
    if gsl_71_cp < 0 or gsl_71_cp > 1114111 then
      give yes
    end
    if gsl_71_cp >= 32 and gsl_71_cp <= 126 then
      give no
    end
    if (gsl_71_cp >= 768 and gsl_71_cp <= 879 and gsl_71_cp != 847) or (gsl_71_cp >= 1155 and gsl_71_cp <= 1161) then
      give no
    end
    if gsl_71_cp >= 64976 then
      if gsl_71_cp <= 65007 or gsl_71_cp % 65536 >= 65534 then
        give yes
      end
    end
    // Deny all UCD Default_Ignorable_Code_Point code points (including Hangul
    // fillers U+115F/U+1160/U+3164/U+FFA0, Mongolian free variation selectors
    // U+180B..U+180D/U+180F, and supplementary tag/variation selectors like
    // U+E0080-U+E00FF/U+E01F0-U+E0FFF) except U+200D ZWJ (context-validated)
    // and U+FE00..U+FE0F presentation selectors.
    if gsl_71_cp != 8205 then
      if gsl_71_cp == 173 or gsl_71_cp == 847 or gsl_71_cp == 1564 then
        give yes
      end
      if (gsl_71_cp >= 4447 and gsl_71_cp <= 4448) or (gsl_71_cp >= 6068 and gsl_71_cp <= 6069) or (gsl_71_cp >= 6155 and gsl_71_cp <= 6159) then
        give yes
      end
      if (gsl_71_cp >= 8203 and gsl_71_cp <= 8204) or (gsl_71_cp >= 8206 and gsl_71_cp <= 8207) or (gsl_71_cp >= 8234 and gsl_71_cp <= 8238) or (gsl_71_cp >= 8288 and gsl_71_cp <= 8303) then
        give yes
      end
      if gsl_71_cp == 12644 or gsl_71_cp == 65279 or gsl_71_cp == 65440 then
        give yes
      end
      if gsl_71_cp >= 65520 and gsl_71_cp <= 65528 then
        give yes
      end
      if (gsl_71_cp >= 113824 and gsl_71_cp <= 113827) or (gsl_71_cp >= 119155 and gsl_71_cp <= 119162) then
        give yes
      end
      if gsl_71_cp >= 917504 and gsl_71_cp <= 921599 then
        give yes
      end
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
    if gsl_71_cp < 4447 then
      give no
    end
    if gsl_71_cp <= 4448 then
      give yes
    end
    if gsl_71_cp < 6068 then
      give no
    end
    if gsl_71_cp <= 6069 then
      give yes
    end
    if gsl_71_cp < 6155 then
      give no
    end
    if gsl_71_cp <= 6159 then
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
    if gsl_71_cp < 12644 then
      give no
    end
    if gsl_71_cp == 12644 then
      give yes
    end
    if gsl_71_cp < 65279 then
      give no
    end
    if gsl_71_cp == 65279 then
      give yes
    end
    if gsl_71_cp < 65440 then
      give no
    end
    if gsl_71_cp == 65440 then
      give yes
    end
    if gsl_71_cp < 65520 then
      give no
    end
    if gsl_71_cp <= 65528 then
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
    if gsl_71_cp <= 921599 then
      give yes
    end
    give no
  end

  to is_emoji_zwj_codepoint(gsl_71b_cp)
    if not (is_finite_number(gsl_71b_cp)) then
      give no
    end
    if gsl_71b_cp != floor(gsl_71b_cp) then
      give no
    end
    if gsl_71b_cp < 0 or gsl_71b_cp > 1114111 then
      give no
    end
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
    if not (is_finite_number(gsl_71c_cp)) then
      give no
    end
    if gsl_71c_cp != floor(gsl_71c_cp) then
      give no
    end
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

  // Generated from Unicode UCD 16.0.0 General_Category Mn, Mc, Me plus
  // Other_Grapheme_Extend (U+FF9E..U+FF9F, U+1F3FB..U+1F3FF). Ranges are
  // sorted, disjoint, and non-adjacent; boundary checks fail closed.
  to is_cluster_mark_codepoint(gsl_71m_cp)
    // Validate integer/finite/range before every range fast path so malformed
    // fractional or non-finite codepoints always fail closed.
    if not (is_finite_number(gsl_71m_cp)) then
      give no
    end
    if gsl_71m_cp != floor(gsl_71m_cp) then
      give no
    end
    if gsl_71m_cp < 0 or gsl_71m_cp > 1114111 then
      give no
    end
    // U+034F COMBINING GRAPHEME JOINER is Default_Ignorable and denied
    // even though its General_Category is Mn.
    if gsl_71m_cp == 847 then
      give no
    end
    if gsl_71m_cp >= 768 and gsl_71m_cp <= 879 then
      give yes
    end
    if gsl_71m_cp >= 32 and gsl_71m_cp <= 126 then
      give no
    end
    if gsl_71m_cp == 12441 or gsl_71m_cp == 12442 then
      give yes
    end
    // Generated from Unicode UCD 16.0.0 General_Category Mn, Mc, Me plus
    // Other_Grapheme_Extend (U+FF9E..U+FF9F, U+1F3FB..U+1F3FF). Balanced
    // binary search over sorted, disjoint ranges.
    if gsl_71m_cp >= 127995 and gsl_71m_cp <= 127999 then
      give yes
    end
    if gsl_71m_cp < 43014 then
      if gsl_71m_cp < 3315 then
        if gsl_71m_cp < 2620 then
          if gsl_71m_cp < 2075 then
            if gsl_71m_cp < 1750 then
              if gsl_71m_cp < 1476 then
                if gsl_71m_cp < 1425 then
                  if gsl_71m_cp < 1155 then
                    if gsl_71m_cp >= 768 and gsl_71m_cp <= 879 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 1155 and gsl_71m_cp <= 1161 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 1471 then
                    if gsl_71m_cp >= 1425 and gsl_71m_cp <= 1469 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 1473 then
                      if gsl_71m_cp == 1471 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 1473 and gsl_71m_cp <= 1474 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 1552 then
                  if gsl_71m_cp < 1479 then
                    if gsl_71m_cp >= 1476 and gsl_71m_cp <= 1477 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 1479 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 1611 then
                    if gsl_71m_cp >= 1552 and gsl_71m_cp <= 1562 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 1648 then
                      if gsl_71m_cp >= 1611 and gsl_71m_cp <= 1631 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 1648 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 1840 then
                if gsl_71m_cp < 1767 then
                  if gsl_71m_cp < 1759 then
                    if gsl_71m_cp >= 1750 and gsl_71m_cp <= 1756 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 1759 and gsl_71m_cp <= 1764 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 1770 then
                    if gsl_71m_cp >= 1767 and gsl_71m_cp <= 1768 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 1809 then
                      if gsl_71m_cp >= 1770 and gsl_71m_cp <= 1773 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 1809 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 2027 then
                  if gsl_71m_cp < 1958 then
                    if gsl_71m_cp >= 1840 and gsl_71m_cp <= 1866 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 1958 and gsl_71m_cp <= 1968 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 2045 then
                    if gsl_71m_cp >= 2027 and gsl_71m_cp <= 2035 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 2070 then
                      if gsl_71m_cp == 2045 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 2070 and gsl_71m_cp <= 2073 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            end
          else
            if gsl_71m_cp < 2402 then
              if gsl_71m_cp < 2250 then
                if gsl_71m_cp < 2089 then
                  if gsl_71m_cp < 2085 then
                    if gsl_71m_cp >= 2075 and gsl_71m_cp <= 2083 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 2085 and gsl_71m_cp <= 2087 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 2137 then
                    if gsl_71m_cp >= 2089 and gsl_71m_cp <= 2093 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 2199 then
                      if gsl_71m_cp >= 2137 and gsl_71m_cp <= 2139 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 2199 and gsl_71m_cp <= 2207 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 2362 then
                  if gsl_71m_cp < 2275 then
                    if gsl_71m_cp >= 2250 and gsl_71m_cp <= 2273 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 2275 and gsl_71m_cp <= 2307 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 2366 then
                    if gsl_71m_cp >= 2362 and gsl_71m_cp <= 2364 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 2385 then
                      if gsl_71m_cp >= 2366 and gsl_71m_cp <= 2383 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 2385 and gsl_71m_cp <= 2391 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 2507 then
                if gsl_71m_cp < 2492 then
                  if gsl_71m_cp < 2433 then
                    if gsl_71m_cp >= 2402 and gsl_71m_cp <= 2403 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 2433 and gsl_71m_cp <= 2435 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 2494 then
                    if gsl_71m_cp == 2492 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 2503 then
                      if gsl_71m_cp >= 2494 and gsl_71m_cp <= 2500 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 2503 and gsl_71m_cp <= 2504 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 2530 then
                  if gsl_71m_cp < 2519 then
                    if gsl_71m_cp >= 2507 and gsl_71m_cp <= 2509 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 2519 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 2558 then
                    if gsl_71m_cp >= 2530 and gsl_71m_cp <= 2531 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 2561 then
                      if gsl_71m_cp == 2558 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 2561 and gsl_71m_cp <= 2563 then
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
          if gsl_71m_cp < 2914 then
            if gsl_71m_cp < 2759 then
              if gsl_71m_cp < 2672 then
                if gsl_71m_cp < 2631 then
                  if gsl_71m_cp < 2622 then
                    if gsl_71m_cp == 2620 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 2622 and gsl_71m_cp <= 2626 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 2635 then
                    if gsl_71m_cp >= 2631 and gsl_71m_cp <= 2632 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 2641 then
                      if gsl_71m_cp >= 2635 and gsl_71m_cp <= 2637 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 2641 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 2689 then
                  if gsl_71m_cp < 2677 then
                    if gsl_71m_cp >= 2672 and gsl_71m_cp <= 2673 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 2677 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 2748 then
                    if gsl_71m_cp >= 2689 and gsl_71m_cp <= 2691 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 2750 then
                      if gsl_71m_cp == 2748 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 2750 and gsl_71m_cp <= 2757 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 2876 then
                if gsl_71m_cp < 2786 then
                  if gsl_71m_cp < 2763 then
                    if gsl_71m_cp >= 2759 and gsl_71m_cp <= 2761 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 2763 and gsl_71m_cp <= 2765 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 2810 then
                    if gsl_71m_cp >= 2786 and gsl_71m_cp <= 2787 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 2817 then
                      if gsl_71m_cp >= 2810 and gsl_71m_cp <= 2815 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 2817 and gsl_71m_cp <= 2819 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 2887 then
                  if gsl_71m_cp < 2878 then
                    if gsl_71m_cp == 2876 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 2878 and gsl_71m_cp <= 2884 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 2891 then
                    if gsl_71m_cp >= 2887 and gsl_71m_cp <= 2888 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 2901 then
                      if gsl_71m_cp >= 2891 and gsl_71m_cp <= 2893 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 2901 and gsl_71m_cp <= 2903 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            end
          else
            if gsl_71m_cp < 3146 then
              if gsl_71m_cp < 3031 then
                if gsl_71m_cp < 3006 then
                  if gsl_71m_cp < 2946 then
                    if gsl_71m_cp >= 2914 and gsl_71m_cp <= 2915 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 2946 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3014 then
                    if gsl_71m_cp >= 3006 and gsl_71m_cp <= 3010 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 3018 then
                      if gsl_71m_cp >= 3014 and gsl_71m_cp <= 3016 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 3018 and gsl_71m_cp <= 3021 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 3132 then
                  if gsl_71m_cp < 3072 then
                    if gsl_71m_cp == 3031 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 3072 and gsl_71m_cp <= 3076 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3134 then
                    if gsl_71m_cp == 3132 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 3142 then
                      if gsl_71m_cp >= 3134 and gsl_71m_cp <= 3140 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 3142 and gsl_71m_cp <= 3144 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 3262 then
                if gsl_71m_cp < 3170 then
                  if gsl_71m_cp < 3157 then
                    if gsl_71m_cp >= 3146 and gsl_71m_cp <= 3149 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 3157 and gsl_71m_cp <= 3158 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3201 then
                    if gsl_71m_cp >= 3170 and gsl_71m_cp <= 3171 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 3260 then
                      if gsl_71m_cp >= 3201 and gsl_71m_cp <= 3203 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 3260 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 3274 then
                  if gsl_71m_cp < 3270 then
                    if gsl_71m_cp >= 3262 and gsl_71m_cp <= 3268 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 3270 and gsl_71m_cp <= 3272 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3285 then
                    if gsl_71m_cp >= 3274 and gsl_71m_cp <= 3277 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 3298 then
                      if gsl_71m_cp >= 3285 and gsl_71m_cp <= 3286 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 3298 and gsl_71m_cp <= 3299 then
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
      else
        if gsl_71m_cp < 5906 then
          if gsl_71m_cp < 3864 then
            if gsl_71m_cp < 3535 then
              if gsl_71m_cp < 3402 then
                if gsl_71m_cp < 3387 then
                  if gsl_71m_cp < 3328 then
                    if gsl_71m_cp == 3315 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 3328 and gsl_71m_cp <= 3331 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3390 then
                    if gsl_71m_cp >= 3387 and gsl_71m_cp <= 3388 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 3398 then
                      if gsl_71m_cp >= 3390 and gsl_71m_cp <= 3396 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 3398 and gsl_71m_cp <= 3400 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 3426 then
                  if gsl_71m_cp < 3415 then
                    if gsl_71m_cp >= 3402 and gsl_71m_cp <= 3405 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 3415 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3457 then
                    if gsl_71m_cp >= 3426 and gsl_71m_cp <= 3427 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 3530 then
                      if gsl_71m_cp >= 3457 and gsl_71m_cp <= 3459 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 3530 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 3636 then
                if gsl_71m_cp < 3544 then
                  if gsl_71m_cp < 3542 then
                    if gsl_71m_cp >= 3535 and gsl_71m_cp <= 3540 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 3542 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3570 then
                    if gsl_71m_cp >= 3544 and gsl_71m_cp <= 3551 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 3633 then
                      if gsl_71m_cp >= 3570 and gsl_71m_cp <= 3571 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 3633 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 3761 then
                  if gsl_71m_cp < 3655 then
                    if gsl_71m_cp >= 3636 and gsl_71m_cp <= 3642 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 3655 and gsl_71m_cp <= 3662 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3764 then
                    if gsl_71m_cp == 3761 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 3784 then
                      if gsl_71m_cp >= 3764 and gsl_71m_cp <= 3772 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 3784 and gsl_71m_cp <= 3790 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            end
          else
            if gsl_71m_cp < 4139 then
              if gsl_71m_cp < 3953 then
                if gsl_71m_cp < 3895 then
                  if gsl_71m_cp < 3893 then
                    if gsl_71m_cp >= 3864 and gsl_71m_cp <= 3865 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 3893 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3897 then
                    if gsl_71m_cp == 3895 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 3902 then
                      if gsl_71m_cp == 3897 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 3902 and gsl_71m_cp <= 3903 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 3981 then
                  if gsl_71m_cp < 3974 then
                    if gsl_71m_cp >= 3953 and gsl_71m_cp <= 3972 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 3974 and gsl_71m_cp <= 3975 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 3993 then
                    if gsl_71m_cp >= 3981 and gsl_71m_cp <= 3991 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 4038 then
                      if gsl_71m_cp >= 3993 and gsl_71m_cp <= 4028 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 4038 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 4209 then
                if gsl_71m_cp < 4190 then
                  if gsl_71m_cp < 4182 then
                    if gsl_71m_cp >= 4139 and gsl_71m_cp <= 4158 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 4182 and gsl_71m_cp <= 4185 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 4194 then
                    if gsl_71m_cp >= 4190 and gsl_71m_cp <= 4192 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 4199 then
                      if gsl_71m_cp >= 4194 and gsl_71m_cp <= 4196 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 4199 and gsl_71m_cp <= 4205 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 4239 then
                  if gsl_71m_cp < 4226 then
                    if gsl_71m_cp >= 4209 and gsl_71m_cp <= 4212 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 4226 and gsl_71m_cp <= 4237 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 4250 then
                    if gsl_71m_cp == 4239 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 4957 then
                      if gsl_71m_cp >= 4250 and gsl_71m_cp <= 4253 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 4957 and gsl_71m_cp <= 4959 then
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
          if gsl_71m_cp < 7040 then
            if gsl_71m_cp < 6432 then
              if gsl_71m_cp < 6109 then
                if gsl_71m_cp < 5970 then
                  if gsl_71m_cp < 5938 then
                    if gsl_71m_cp >= 5906 and gsl_71m_cp <= 5909 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 5938 and gsl_71m_cp <= 5940 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 6002 then
                    if gsl_71m_cp >= 5970 and gsl_71m_cp <= 5971 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 6068 then
                      if gsl_71m_cp >= 6002 and gsl_71m_cp <= 6003 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 6068 and gsl_71m_cp <= 6099 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 6159 then
                  if gsl_71m_cp < 6155 then
                    if gsl_71m_cp == 6109 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 6155 and gsl_71m_cp <= 6157 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 6277 then
                    if gsl_71m_cp == 6159 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 6313 then
                      if gsl_71m_cp >= 6277 and gsl_71m_cp <= 6278 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 6313 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 6783 then
                if gsl_71m_cp < 6679 then
                  if gsl_71m_cp < 6448 then
                    if gsl_71m_cp >= 6432 and gsl_71m_cp <= 6443 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 6448 and gsl_71m_cp <= 6459 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 6741 then
                    if gsl_71m_cp >= 6679 and gsl_71m_cp <= 6683 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 6752 then
                      if gsl_71m_cp >= 6741 and gsl_71m_cp <= 6750 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 6752 and gsl_71m_cp <= 6780 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 6912 then
                  if gsl_71m_cp < 6832 then
                    if gsl_71m_cp == 6783 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 6832 and gsl_71m_cp <= 6862 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 6964 then
                    if gsl_71m_cp >= 6912 and gsl_71m_cp <= 6916 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 7019 then
                      if gsl_71m_cp >= 6964 and gsl_71m_cp <= 6980 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 7019 and gsl_71m_cp <= 7027 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            end
          else
            if gsl_71m_cp < 8400 then
              if gsl_71m_cp < 7380 then
                if gsl_71m_cp < 7142 then
                  if gsl_71m_cp < 7073 then
                    if gsl_71m_cp >= 7040 and gsl_71m_cp <= 7042 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 7073 and gsl_71m_cp <= 7085 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 7204 then
                    if gsl_71m_cp >= 7142 and gsl_71m_cp <= 7155 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 7376 then
                      if gsl_71m_cp >= 7204 and gsl_71m_cp <= 7223 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 7376 and gsl_71m_cp <= 7378 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 7412 then
                  if gsl_71m_cp < 7405 then
                    if gsl_71m_cp >= 7380 and gsl_71m_cp <= 7400 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 7405 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 7415 then
                    if gsl_71m_cp == 7412 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 7616 then
                      if gsl_71m_cp >= 7415 and gsl_71m_cp <= 7417 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 7616 and gsl_71m_cp <= 7679 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 12441 then
                if gsl_71m_cp < 11647 then
                  if gsl_71m_cp < 11503 then
                    if gsl_71m_cp >= 8400 and gsl_71m_cp <= 8432 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 11503 and gsl_71m_cp <= 11505 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 11744 then
                    if gsl_71m_cp == 11647 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 12330 then
                      if gsl_71m_cp >= 11744 and gsl_71m_cp <= 11775 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 12330 and gsl_71m_cp <= 12335 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 42654 then
                  if gsl_71m_cp < 42607 then
                    if gsl_71m_cp >= 12441 and gsl_71m_cp <= 12442 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 42612 then
                      if gsl_71m_cp >= 42607 and gsl_71m_cp <= 42610 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 42612 and gsl_71m_cp <= 42621 then
                        give yes
                      end
                      give no
                    end
                  end
                else
                  if gsl_71m_cp < 42736 then
                    if gsl_71m_cp >= 42654 and gsl_71m_cp <= 42655 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 43010 then
                      if gsl_71m_cp >= 42736 and gsl_71m_cp <= 42737 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 43010 then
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
    else
      if gsl_71m_cp < 70709 then
        if gsl_71m_cp < 68969 then
          if gsl_71m_cp < 43710 then
            if gsl_71m_cp < 43392 then
              if gsl_71m_cp < 43188 then
                if gsl_71m_cp < 43043 then
                  if gsl_71m_cp < 43019 then
                    if gsl_71m_cp == 43014 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 43019 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 43052 then
                    if gsl_71m_cp >= 43043 and gsl_71m_cp <= 43047 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 43136 then
                      if gsl_71m_cp == 43052 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 43136 and gsl_71m_cp <= 43137 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 43263 then
                  if gsl_71m_cp < 43232 then
                    if gsl_71m_cp >= 43188 and gsl_71m_cp <= 43205 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 43232 and gsl_71m_cp <= 43249 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 43302 then
                    if gsl_71m_cp == 43263 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 43335 then
                      if gsl_71m_cp >= 43302 and gsl_71m_cp <= 43309 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 43335 and gsl_71m_cp <= 43347 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 43596 then
                if gsl_71m_cp < 43493 then
                  if gsl_71m_cp < 43443 then
                    if gsl_71m_cp >= 43392 and gsl_71m_cp <= 43395 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 43443 and gsl_71m_cp <= 43456 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 43561 then
                    if gsl_71m_cp == 43493 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 43587 then
                      if gsl_71m_cp >= 43561 and gsl_71m_cp <= 43574 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 43587 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 43696 then
                  if gsl_71m_cp < 43643 then
                    if gsl_71m_cp >= 43596 and gsl_71m_cp <= 43597 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 43643 and gsl_71m_cp <= 43645 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 43698 then
                    if gsl_71m_cp == 43696 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 43703 then
                      if gsl_71m_cp >= 43698 and gsl_71m_cp <= 43700 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 43703 and gsl_71m_cp <= 43704 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            end
          else
            if gsl_71m_cp < 66045 then
              if gsl_71m_cp < 44012 then
                if gsl_71m_cp < 43755 then
                  if gsl_71m_cp < 43713 then
                    if gsl_71m_cp >= 43710 and gsl_71m_cp <= 43711 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 43713 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 43765 then
                    if gsl_71m_cp >= 43755 and gsl_71m_cp <= 43759 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 44003 then
                      if gsl_71m_cp >= 43765 and gsl_71m_cp <= 43766 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 44003 and gsl_71m_cp <= 44010 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 65024 then
                  if gsl_71m_cp < 64286 then
                    if gsl_71m_cp >= 44012 and gsl_71m_cp <= 44013 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 64286 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 65056 then
                    if gsl_71m_cp >= 65024 and gsl_71m_cp <= 65039 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 65438 then
                      if gsl_71m_cp >= 65056 and gsl_71m_cp <= 65071 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 65438 and gsl_71m_cp <= 65439 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 68108 then
                if gsl_71m_cp < 66422 then
                  if gsl_71m_cp < 66272 then
                    if gsl_71m_cp == 66045 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 66272 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 68097 then
                    if gsl_71m_cp >= 66422 and gsl_71m_cp <= 66426 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 68101 then
                      if gsl_71m_cp >= 68097 and gsl_71m_cp <= 68099 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 68101 and gsl_71m_cp <= 68102 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 68159 then
                  if gsl_71m_cp < 68152 then
                    if gsl_71m_cp >= 68108 and gsl_71m_cp <= 68111 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 68152 and gsl_71m_cp <= 68154 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 68325 then
                    if gsl_71m_cp == 68159 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 68900 then
                      if gsl_71m_cp >= 68325 and gsl_71m_cp <= 68326 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 68900 and gsl_71m_cp <= 68903 then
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
          if gsl_71m_cp < 70188 then
            if gsl_71m_cp < 69808 then
              if gsl_71m_cp < 69632 then
                if gsl_71m_cp < 69372 then
                  if gsl_71m_cp < 69291 then
                    if gsl_71m_cp >= 68969 and gsl_71m_cp <= 68973 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 69291 and gsl_71m_cp <= 69292 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 69446 then
                    if gsl_71m_cp >= 69372 and gsl_71m_cp <= 69375 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 69506 then
                      if gsl_71m_cp >= 69446 and gsl_71m_cp <= 69456 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 69506 and gsl_71m_cp <= 69509 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 69744 then
                  if gsl_71m_cp < 69688 then
                    if gsl_71m_cp >= 69632 and gsl_71m_cp <= 69634 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 69688 and gsl_71m_cp <= 69702 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 69747 then
                    if gsl_71m_cp == 69744 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 69759 then
                      if gsl_71m_cp >= 69747 and gsl_71m_cp <= 69748 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 69759 and gsl_71m_cp <= 69762 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 70003 then
                if gsl_71m_cp < 69888 then
                  if gsl_71m_cp < 69826 then
                    if gsl_71m_cp >= 69808 and gsl_71m_cp <= 69818 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 69826 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 69927 then
                    if gsl_71m_cp >= 69888 and gsl_71m_cp <= 69890 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 69957 then
                      if gsl_71m_cp >= 69927 and gsl_71m_cp <= 69940 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 69957 and gsl_71m_cp <= 69958 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 70067 then
                  if gsl_71m_cp < 70016 then
                    if gsl_71m_cp == 70003 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 70016 and gsl_71m_cp <= 70018 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 70089 then
                    if gsl_71m_cp >= 70067 and gsl_71m_cp <= 70080 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 70094 then
                      if gsl_71m_cp >= 70089 and gsl_71m_cp <= 70092 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 70094 and gsl_71m_cp <= 70095 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            end
          else
            if gsl_71m_cp < 70498 then
              if gsl_71m_cp < 70459 then
                if gsl_71m_cp < 70209 then
                  if gsl_71m_cp < 70206 then
                    if gsl_71m_cp >= 70188 and gsl_71m_cp <= 70199 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 70206 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 70367 then
                    if gsl_71m_cp == 70209 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 70400 then
                      if gsl_71m_cp >= 70367 and gsl_71m_cp <= 70378 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 70400 and gsl_71m_cp <= 70403 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 70471 then
                  if gsl_71m_cp < 70462 then
                    if gsl_71m_cp >= 70459 and gsl_71m_cp <= 70460 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 70462 and gsl_71m_cp <= 70468 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 70475 then
                    if gsl_71m_cp >= 70471 and gsl_71m_cp <= 70472 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 70487 then
                      if gsl_71m_cp >= 70475 and gsl_71m_cp <= 70477 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 70487 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 70597 then
                if gsl_71m_cp < 70512 then
                  if gsl_71m_cp < 70502 then
                    if gsl_71m_cp >= 70498 and gsl_71m_cp <= 70499 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 70502 and gsl_71m_cp <= 70508 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 70584 then
                    if gsl_71m_cp >= 70512 and gsl_71m_cp <= 70516 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 70594 then
                      if gsl_71m_cp >= 70584 and gsl_71m_cp <= 70592 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 70594 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 70604 then
                  if gsl_71m_cp < 70599 then
                    if gsl_71m_cp == 70597 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 70599 and gsl_71m_cp <= 70602 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 70610 then
                    if gsl_71m_cp >= 70604 and gsl_71m_cp <= 70608 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 70625 then
                      if gsl_71m_cp == 70610 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 70625 and gsl_71m_cp <= 70626 then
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
      else
        if gsl_71m_cp < 73534 then
          if gsl_71m_cp < 72251 then
            if gsl_71m_cp < 71984 then
              if gsl_71m_cp < 71132 then
                if gsl_71m_cp < 70832 then
                  if gsl_71m_cp < 70750 then
                    if gsl_71m_cp >= 70709 and gsl_71m_cp <= 70726 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 70750 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 71087 then
                    if gsl_71m_cp >= 70832 and gsl_71m_cp <= 70851 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 71096 then
                      if gsl_71m_cp >= 71087 and gsl_71m_cp <= 71093 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 71096 and gsl_71m_cp <= 71104 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 71339 then
                  if gsl_71m_cp < 71216 then
                    if gsl_71m_cp >= 71132 and gsl_71m_cp <= 71133 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 71216 and gsl_71m_cp <= 71232 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 71453 then
                    if gsl_71m_cp >= 71339 and gsl_71m_cp <= 71351 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 71724 then
                      if gsl_71m_cp >= 71453 and gsl_71m_cp <= 71467 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 71724 and gsl_71m_cp <= 71738 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 72145 then
                if gsl_71m_cp < 71995 then
                  if gsl_71m_cp < 71991 then
                    if gsl_71m_cp >= 71984 and gsl_71m_cp <= 71989 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 71991 and gsl_71m_cp <= 71992 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 72000 then
                    if gsl_71m_cp >= 71995 and gsl_71m_cp <= 71998 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 72002 then
                      if gsl_71m_cp == 72000 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 72002 and gsl_71m_cp <= 72003 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 72164 then
                  if gsl_71m_cp < 72154 then
                    if gsl_71m_cp >= 72145 and gsl_71m_cp <= 72151 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 72154 and gsl_71m_cp <= 72160 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 72193 then
                    if gsl_71m_cp == 72164 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 72243 then
                      if gsl_71m_cp >= 72193 and gsl_71m_cp <= 72202 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 72243 and gsl_71m_cp <= 72249 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            end
          else
            if gsl_71m_cp < 73020 then
              if gsl_71m_cp < 72760 then
                if gsl_71m_cp < 72273 then
                  if gsl_71m_cp < 72263 then
                    if gsl_71m_cp >= 72251 and gsl_71m_cp <= 72254 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 72263 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 72330 then
                    if gsl_71m_cp >= 72273 and gsl_71m_cp <= 72283 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 72751 then
                      if gsl_71m_cp >= 72330 and gsl_71m_cp <= 72345 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 72751 and gsl_71m_cp <= 72758 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 72873 then
                  if gsl_71m_cp < 72850 then
                    if gsl_71m_cp >= 72760 and gsl_71m_cp <= 72767 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 72850 and gsl_71m_cp <= 72871 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 73009 then
                    if gsl_71m_cp >= 72873 and gsl_71m_cp <= 72886 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 73018 then
                      if gsl_71m_cp >= 73009 and gsl_71m_cp <= 73014 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 73018 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 73107 then
                if gsl_71m_cp < 73031 then
                  if gsl_71m_cp < 73023 then
                    if gsl_71m_cp >= 73020 and gsl_71m_cp <= 73021 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 73023 and gsl_71m_cp <= 73029 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 73098 then
                    if gsl_71m_cp == 73031 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 73104 then
                      if gsl_71m_cp >= 73098 and gsl_71m_cp <= 73102 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 73104 and gsl_71m_cp <= 73105 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 73472 then
                  if gsl_71m_cp < 73459 then
                    if gsl_71m_cp >= 73107 and gsl_71m_cp <= 73111 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 73459 and gsl_71m_cp <= 73462 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 73475 then
                    if gsl_71m_cp >= 73472 and gsl_71m_cp <= 73473 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 73524 then
                      if gsl_71m_cp == 73475 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 73524 and gsl_71m_cp <= 73530 then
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
          if gsl_71m_cp < 119362 then
            if gsl_71m_cp < 94180 then
              if gsl_71m_cp < 92912 then
                if gsl_71m_cp < 78912 then
                  if gsl_71m_cp < 73562 then
                    if gsl_71m_cp >= 73534 and gsl_71m_cp <= 73538 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp == 73562 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 78919 then
                    if gsl_71m_cp == 78912 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 90398 then
                      if gsl_71m_cp >= 78919 and gsl_71m_cp <= 78933 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 90398 and gsl_71m_cp <= 90415 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 94031 then
                  if gsl_71m_cp < 92976 then
                    if gsl_71m_cp >= 92912 and gsl_71m_cp <= 92916 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 92976 and gsl_71m_cp <= 92982 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 94033 then
                    if gsl_71m_cp == 94031 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 94095 then
                      if gsl_71m_cp >= 94033 and gsl_71m_cp <= 94087 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 94095 and gsl_71m_cp <= 94098 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 119141 then
                if gsl_71m_cp < 113821 then
                  if gsl_71m_cp < 94192 then
                    if gsl_71m_cp == 94180 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 94192 and gsl_71m_cp <= 94193 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 118528 then
                    if gsl_71m_cp >= 113821 and gsl_71m_cp <= 113822 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 118576 then
                      if gsl_71m_cp >= 118528 and gsl_71m_cp <= 118573 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 118576 and gsl_71m_cp <= 118598 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 119163 then
                  if gsl_71m_cp < 119149 then
                    if gsl_71m_cp >= 119141 and gsl_71m_cp <= 119145 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 119149 and gsl_71m_cp <= 119154 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 119173 then
                    if gsl_71m_cp >= 119163 and gsl_71m_cp <= 119170 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 119210 then
                      if gsl_71m_cp >= 119173 and gsl_71m_cp <= 119179 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 119210 and gsl_71m_cp <= 119213 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            end
          else
            if gsl_71m_cp < 122915 then
              if gsl_71m_cp < 121499 then
                if gsl_71m_cp < 121403 then
                  if gsl_71m_cp < 121344 then
                    if gsl_71m_cp >= 119362 and gsl_71m_cp <= 119364 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 121344 and gsl_71m_cp <= 121398 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 121461 then
                    if gsl_71m_cp >= 121403 and gsl_71m_cp <= 121452 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 121476 then
                      if gsl_71m_cp == 121461 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 121476 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 122880 then
                  if gsl_71m_cp < 121505 then
                    if gsl_71m_cp >= 121499 and gsl_71m_cp <= 121503 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 121505 and gsl_71m_cp <= 121519 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 122888 then
                    if gsl_71m_cp >= 122880 and gsl_71m_cp <= 122886 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 122907 then
                      if gsl_71m_cp >= 122888 and gsl_71m_cp <= 122904 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 122907 and gsl_71m_cp <= 122913 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              end
            else
              if gsl_71m_cp < 123628 then
                if gsl_71m_cp < 123023 then
                  if gsl_71m_cp < 122918 then
                    if gsl_71m_cp >= 122915 and gsl_71m_cp <= 122916 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp >= 122918 and gsl_71m_cp <= 122922 then
                      give yes
                    end
                    give no
                  end
                else
                  if gsl_71m_cp < 123184 then
                    if gsl_71m_cp == 123023 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 123566 then
                      if gsl_71m_cp >= 123184 and gsl_71m_cp <= 123190 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp == 123566 then
                        give yes
                      end
                      give no
                    end
                  end
                end
              else
                if gsl_71m_cp < 125136 then
                  if gsl_71m_cp < 124140 then
                    if gsl_71m_cp >= 123628 and gsl_71m_cp <= 123631 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 124398 then
                      if gsl_71m_cp >= 124140 and gsl_71m_cp <= 124143 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 124398 and gsl_71m_cp <= 124399 then
                        give yes
                      end
                      give no
                    end
                  end
                else
                  if gsl_71m_cp < 125252 then
                    if gsl_71m_cp >= 125136 and gsl_71m_cp <= 125142 then
                      give yes
                    end
                    give no
                  else
                    if gsl_71m_cp < 917760 then
                      if gsl_71m_cp >= 125252 and gsl_71m_cp <= 125258 then
                        give yes
                      end
                      give no
                    else
                      if gsl_71m_cp >= 917760 and gsl_71m_cp <= 917999 then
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
    end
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

  to is_cluster_continuation_codepoint(gsl_cc_cp)
    if not (is_finite_number(gsl_cc_cp)) then
      give yes
    end
    if gsl_cc_cp != floor(gsl_cc_cp) then
      give yes
    end
    if gsl_cc_cp < 0 or gsl_cc_cp > 1114111 then
      give yes
    end
    if is_cluster_mark_codepoint(gsl_cc_cp) then
      give yes
    end
    if gsl_cc_cp == 8205 then
      give yes
    end
    if gsl_cc_cp >= 65024 and gsl_cc_cp <= 65039 then
      give yes
    end
    if gsl_cc_cp >= 917760 and gsl_cc_cp <= 917999 then
      give yes
    end
    if gsl_cc_cp >= 127462 and gsl_cc_cp <= 127487 then
      give yes
    end
    if gsl_cc_cp >= 127995 and gsl_cc_cp <= 127999 then
      give yes
    end
    if (gsl_cc_cp >= 4448 and gsl_cc_cp <= 4607) or (gsl_cc_cp >= 43360 and gsl_cc_cp <= 43391) or (gsl_cc_cp >= 55216 and gsl_cc_cp <= 55295) then
      give yes
    end
    give no
  end

  to prefix_cut_at_cluster_boundary(gsl_pcb_s, gsl_pcb_cut)
    if not (is_text(gsl_pcb_s)) then
      give no
    end
    if not (is_finite_number(gsl_pcb_cut)) then
      give no
    end
    if gsl_pcb_cut < 0 or gsl_pcb_cut != floor(gsl_pcb_cut) then
      give no
    end
    if bounded_text_length(gsl_pcb_s, gsl_pcb_cut) <= gsl_pcb_cut then
      give yes
    end
    if gsl_pcb_cut > 0 then
      let gsl_pcb_prev = text.slice(gsl_pcb_s, gsl_pcb_cut - 1, 1)
      if length of gsl_pcb_prev > 0 then
        if codepoint_from_char(gsl_pcb_prev) == 8205 then
          give no
        end
      end
    end
    let gsl_pcb_next = text.slice(gsl_pcb_s, gsl_pcb_cut, 1)
    if length of gsl_pcb_next == 0 then
      give yes
    end
    let gsl_pcb_cp = codepoint_from_char(gsl_pcb_next)
    if is_cluster_continuation_codepoint(gsl_pcb_cp) then
      give no
    end
    give yes
  end

  to cache_key_cap_for_row_budget(gsl_ckc_budget)
    let gsl_ckc_cap = frame_row_input_budget(gsl_ckc_budget)
    let gsl_ckc_total = gsl_ckc_cap + max_grapheme_cluster_codepoints_value()
    if gsl_ckc_total > max_sanitize_ingress_chars_value() then
      give max_sanitize_ingress_chars_value()
    end
    give gsl_ckc_total
  end

  to cache_key_cap_for_row_width(gsl_ckcw_width)
    let gsl_ckcw_w = clamp_whole(gsl_ckcw_width, 0, 0, max_text_width_value())
    let gsl_ckcw_cap = gsl_ckcw_w + max_grapheme_cluster_codepoints_value()
    if gsl_ckcw_cap > max_label_chars_value() then
      set gsl_ckcw_cap to max_label_chars_value()
    end
    give gsl_ckcw_cap
  end

  to row_cache_key_cap(gsl_rkc_row_budget, gsl_rkc_limit, gsl_rkc_input_budget)
    // The budgeted row sanitizer reads at most min(input_budget, limit) chars
    // plus one maximum grapheme cluster window. Identity must cover that whole
    // readable window so a truncated key can never hide a differing suffix.
    let gsl_rkc_scan = gsl_rkc_input_budget
    if gsl_rkc_scan > gsl_rkc_limit then
      set gsl_rkc_scan to gsl_rkc_limit
    end
    if gsl_rkc_scan < 0 then
      set gsl_rkc_scan to 0
    end
    let gsl_rkc_cap = gsl_rkc_scan + max_grapheme_cluster_codepoints_value()
    if gsl_rkc_cap > max_sanitize_ingress_chars_value() then
      set gsl_rkc_cap to max_sanitize_ingress_chars_value()
    end
    give gsl_rkc_cap
  end

  to row_cache_identity(gsl_rc_raw, gsl_rc_cap)
    // Only cache complete labels whose full character length fits inside the
    // readable window. Over-cap labels are never keyed by a truncated prefix
    // (suffixes can change escape termination, clusters, or visible output).
    if not (is_text(gsl_rc_raw)) then
      give {usable: no, key_len: -1, key_text: "", truncated: no}
    end
    let gsl_rc_c = clamp_whole(gsl_rc_cap, 0, 0, max_sanitize_ingress_chars_value())
    if gsl_rc_c <= 0 then
      give {usable: no, key_len: -1, key_text: "", truncated: no}
    end
    let gsl_rc_len = bounded_text_length(gsl_rc_raw, gsl_rc_c)
    if gsl_rc_len > gsl_rc_c then
      give {usable: no, key_len: gsl_rc_len, key_text: "", truncated: yes}
    end
    give {usable: yes, key_len: gsl_rc_len, key_text: gsl_rc_raw, truncated: no}
  end

  to grapheme_safe_prefix(gsl_gsp_s, gsl_gsp_lim)
    if not (is_text(gsl_gsp_s)) then
      give ""
    end
    let gsl_gsp_n = clamp_whole(gsl_gsp_lim, 0, 0, max_label_chars_value())
    if gsl_gsp_n <= 0 then
      give ""
    end
    if bounded_text_length(gsl_gsp_s, gsl_gsp_n) <= gsl_gsp_n then
      give gsl_gsp_s
    end
    if prefix_cut_at_cluster_boundary(gsl_gsp_s, gsl_gsp_n) then
      give text.slice(gsl_gsp_s, 0, gsl_gsp_n)
    end
    give trim_text_chars(gsl_gsp_s, gsl_gsp_n)
  end

  to trim_text_chars(gsl_72t_s, gsl_72t_lim)
    if not (is_text(gsl_72t_s)) then
      give ""
    end
    let gsl_72t_lim_n = clamp_whole(gsl_72t_lim, 0, 0, max_label_chars_value())
    if gsl_72t_lim_n <= 0 then
      give ""
    end
    if bounded_text_length(gsl_72t_s, gsl_72t_lim_n) <= gsl_72t_lim_n then
      give gsl_72t_s
    end
    if prefix_cut_at_cluster_boundary(gsl_72t_s, gsl_72t_lim_n) then
      give text.slice(gsl_72t_s, 0, gsl_72t_lim_n)
    end
    // Only materialize grapheme clusters in a bounded window covering the
    // requested limit plus one maximum-size legal cluster.
    let gsl_72t_window = gsl_72t_lim_n + max_grapheme_cluster_codepoints_value()
    let gsl_72t_avail = bounded_text_length(gsl_72t_s, gsl_72t_window)
    if gsl_72t_avail > gsl_72t_window then
      set gsl_72t_avail to gsl_72t_window
    end
    let gsl_72t_view = text.slice(gsl_72t_s, 0, gsl_72t_avail)
    let gsl_72t_clusters = text.graphemes(gsl_72t_view)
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
        let gsl_72t_room = gsl_72t_lim_n - gsl_72t_used
        if gsl_72t_room > 0 then
          let gsl_72t_base = trim_cluster_base(gsl_72t_c)
          if length of gsl_72t_base > 0 and length of gsl_72t_base <= gsl_72t_room then
            set gsl_72t_out to push(gsl_72t_out, gsl_72t_base)
          end
        end
        break
      end
    end
    give join(gsl_72t_out, "")
  end

  to is_plain_safe_codepoint(gsl_72f_cp)
    if is_forbidden_codepoint(gsl_72f_cp) then
      give no
    end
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
    let gsl_72f_cap = max_sanitize_ingress_chars_value()
    let gsl_72f_len = bounded_text_length(gsl_72f_s, gsl_72f_cap)
    if gsl_72f_len > gsl_72f_cap then
      give no
    end
    let gsl_72f_chunk = 65536
    let gsl_72f_off = 0
    while gsl_72f_off < gsl_72f_len
      let gsl_72f_take = gsl_72f_len - gsl_72f_off
      if gsl_72f_take > gsl_72f_chunk then
        set gsl_72f_take to gsl_72f_chunk
      end
      let gsl_72f_part = text.slice(gsl_72f_s, gsl_72f_off, gsl_72f_take)
      if regex.is_match(gsl_72f_part, PLAIN_SAFE_NOT_PATTERN) then
        give no
      end
      set gsl_72f_off to gsl_72f_off + gsl_72f_take
    end
    give yes
  end

  to plain_safe_uniform_width(gsl_puw_s)
    if not (is_text(gsl_puw_s)) then
      give 0
    end
    let gsl_puw_cap = max_text_width_value()
    let gsl_puw_len = bounded_text_length(gsl_puw_s, gsl_puw_cap)
    if gsl_puw_len > gsl_puw_cap then
      give 0
    end
    if gsl_puw_len <= 0 then
      give 1
    end
    if not regex.is_match(gsl_puw_s, PLAIN_SAFE_WIDE_NOT_PATTERN) then
      give 2
    end
    if not regex.is_match(gsl_puw_s, PLAIN_SAFE_NARROW_NOT_PATTERN) then
      give 1
    end
    give 0
  end

  to is_unchanged_safe_text(gsl_72u_s)
    // Linear chunked validation for already-display-safe text containing
    // emoji/ZWJ clusters. State is carried explicitly across 65536-character
    // chunks and one extra lookahead codepoint is decoded at chunk tails so
    // ZWJ validation matches whole-string validation exactly.
    if not (is_text(gsl_72u_s)) then
      give no
    end
    let gsl_72u_cap = max_sanitize_ingress_chars_value()
    let gsl_72u_len = bounded_text_length(gsl_72u_s, gsl_72u_cap)
    if gsl_72u_len > gsl_72u_cap then
      give no
    end
    let gsl_72u_prev = -1
    let gsl_72u_zwj = 0
    let gsl_72u_script = 0
    let gsl_72u_emoji = no
    let gsl_72u_marks = 0
    let gsl_72u_cluster = 0
    let gsl_72u_ri = 0
    let gsl_72u_hangul = 0
    let gsl_72u_off = 0
    let gsl_72u_chars = 0
    while gsl_72u_off < gsl_72u_len
      let gsl_72u_take = gsl_72u_len - gsl_72u_off
      if gsl_72u_take > 65536 then
        set gsl_72u_take to 65536
      end
      let gsl_72u_chunk_end = gsl_72u_off + gsl_72u_take
      let gsl_72u_part = text.slice(gsl_72u_s, gsl_72u_off, gsl_72u_take)
      if not regex.is_match(gsl_72u_part, "[^ -~]") then
        // Printable ASCII chunk: every character is its own cluster base and
        // clears ZWJ/mark/emoji/Hangul state.
        set gsl_72u_zwj to 0
        set gsl_72u_script to 0
        set gsl_72u_emoji to no
        set gsl_72u_marks to 0
        set gsl_72u_cluster to 1
        set gsl_72u_ri to 0
        set gsl_72u_hangul to 0
        set gsl_72u_prev to codepoint_from_char(text.slice(gsl_72u_s, gsl_72u_chunk_end - 1, 1))
        set gsl_72u_chars to gsl_72u_chunk_end
        set gsl_72u_off to gsl_72u_chunk_end
      else
        let gsl_72u_peek = gsl_72u_take
        if gsl_72u_chunk_end < gsl_72u_len then
          set gsl_72u_peek to gsl_72u_take + 1
        end
        let gsl_72u_b = bytes.from_text(text.slice(gsl_72u_s, gsl_72u_off, gsl_72u_peek))
        let gsl_72u_n = length of gsl_72u_b
        let gsl_72u_pos = 0
        while gsl_72u_pos < gsl_72u_n and gsl_72u_chars < gsl_72u_chunk_end
          let gsl_72u_b0 = gsl_72u_b[gsl_72u_pos]
          if gsl_72u_b0 >= 32 and gsl_72u_b0 <= 126 then
            set gsl_72u_zwj to 0
            set gsl_72u_script to 0
            set gsl_72u_emoji to no
            set gsl_72u_marks to 0
            set gsl_72u_cluster to 1
            set gsl_72u_ri to 0
            set gsl_72u_hangul to 0
            set gsl_72u_prev to gsl_72u_b0
            set gsl_72u_pos to gsl_72u_pos + 1
          else
            if gsl_72u_b0 < 128 then
              give no
            end
            let gsl_72u_st = utf8_char_step(gsl_72u_b, gsl_72u_n, gsl_72u_pos)
            if gsl_72u_st == 0 then
              give no
            end
            let gsl_72u_cp = codepoint_from_bytes(gsl_72u_b, gsl_72u_pos, gsl_72u_st)
            if is_forbidden_codepoint(gsl_72u_cp) then
              give no
            end
            if gsl_72u_cp == 27 or gsl_72u_cp == 155 or gsl_72u_cp == 157 or gsl_72u_cp == 144 or gsl_72u_cp == 152 or gsl_72u_cp == 158 or gsl_72u_cp == 159 then
              give no
            end
            if gsl_72u_cp == 9 or gsl_72u_cp == 10 or gsl_72u_cp == 13 or gsl_72u_cp == 133 or gsl_72u_cp == 8232 or gsl_72u_cp == 8233 then
              give no
            end
            if gsl_72u_prev == -1 then
              if is_cluster_mark_codepoint(gsl_72u_cp) or gsl_72u_cp == 8205 or (is_zero_width_codepoint(gsl_72u_cp) and not (is_forbidden_codepoint(gsl_72u_cp))) then
                give no
              end
            end
            if gsl_72u_cp == 8205 then
              let gsl_72u_keep = no
              if gsl_72u_chars > 0 and gsl_72u_pos + gsl_72u_st < gsl_72u_n then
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
              if is_cluster_mark_codepoint(gsl_72u_cp) then
                set gsl_72u_marks to gsl_72u_marks + 1
                if gsl_72u_marks > max_combining_marks_value() then
                  give no
                end
              else
                set gsl_72u_marks to 0
              end
            else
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
            let gsl_72u_cont = no
            if gsl_72u_cluster > 0 and codepoint_extends_cluster(gsl_72u_prev, gsl_72u_ri, gsl_72u_hangul, gsl_72u_cp) then
              set gsl_72u_cont to yes
            end
            if gsl_72u_cont then
              set gsl_72u_cluster to gsl_72u_cluster + 1
            else
              set gsl_72u_cluster to 1
              set gsl_72u_ri to 0
              set gsl_72u_hangul to 0
            end
            if gsl_72u_cluster > max_grapheme_cluster_codepoints_value() then
              give no
            end
            if is_regional_indicator_codepoint(gsl_72u_cp) then
              set gsl_72u_ri to gsl_72u_ri + 1
            else
              set gsl_72u_ri to 0
            end
            let gsl_72u_hcat = hangul_category_for_codepoint(gsl_72u_cp)
            if gsl_72u_hcat > 0 then
              set gsl_72u_hangul to gsl_72u_hcat
            else
              if not (is_cluster_mark_codepoint(gsl_72u_cp)) and gsl_72u_cp != 8205 then
                set gsl_72u_hangul to 0
              end
            end
            set gsl_72u_prev to gsl_72u_cp
            set gsl_72u_pos to gsl_72u_pos + gsl_72u_st
          end
          set gsl_72u_chars to gsl_72u_chars + 1
        end
        set gsl_72u_chars to gsl_72u_chunk_end
        set gsl_72u_off to gsl_72u_chunk_end
      end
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
    let gsl_72of_cap = max_sanitize_ingress_chars_value()
    let gsl_72of_len = bounded_text_length(gsl_72of_s, gsl_72of_cap)
    if gsl_72of_len > gsl_72of_cap then
      give {ok: no}
    end
    let gsl_72of_last = -1
    let gsl_72of_off = 0
    while gsl_72of_off < gsl_72of_len
      let gsl_72of_take = gsl_72of_len - gsl_72of_off
      if gsl_72of_take > 65536 then
        set gsl_72of_take to 65536
      end
      let gsl_72of_part = text.slice(gsl_72of_s, gsl_72of_off, gsl_72of_take)
      let gsl_72of_first = text.slice(gsl_72of_part, 0, 1)
      let gsl_72of_uniform = no
      if length of gsl_72of_first > 0 then
        if text.replace(gsl_72of_part, gsl_72of_first, "") == "" then
          set gsl_72of_uniform to yes
        end
      end
      if gsl_72of_uniform then
        let gsl_72of_ucp = codepoint_from_char(gsl_72of_first)
        if gsl_72of_ucp == 9 or gsl_72of_ucp == 10 or gsl_72of_ucp == 13 or gsl_72of_ucp == 133 or gsl_72of_ucp == 8232 or gsl_72of_ucp == 8233 then
          give {ok: no}
        end
        if not (is_forbidden_codepoint(gsl_72of_ucp)) then
          give {ok: no}
        end
        set gsl_72of_last to gsl_72of_ucp
      else
        let gsl_72of_b = bytes.from_text(gsl_72of_part)
        let gsl_72of_n = length of gsl_72of_b
        let gsl_72of_pos = 0
        while gsl_72of_pos < gsl_72of_n
          let gsl_72of_st = utf8_char_step(gsl_72of_b, gsl_72of_n, gsl_72of_pos)
          if gsl_72of_st == 0 then
            give {ok: no}
          end
          let gsl_72of_cp = codepoint_from_bytes(gsl_72of_b, gsl_72of_pos, gsl_72of_st)
          if gsl_72of_cp == 9 or gsl_72of_cp == 10 or gsl_72of_cp == 13 or gsl_72of_cp == 133 or gsl_72of_cp == 8232 or gsl_72of_cp == 8233 then
            give {ok: no}
          end
          if gsl_72of_cp != gsl_72of_last then
            if not (is_forbidden_codepoint(gsl_72of_cp)) then
              give {ok: no}
            end
            set gsl_72of_last to gsl_72of_cp
          end
          set gsl_72of_pos to gsl_72of_pos + gsl_72of_st
        end
      end
      set gsl_72of_off to gsl_72of_off + gsl_72of_take
    end
    give {ok: yes}
  end

  to fast_sanitize_window(gsl_fsw_s)
    // Match the exact preprocessed input window inspected by
    // sanitize_limited_once_carry before its fast-path ladder runs.
    let gsl_fsw_pre = gsl_fsw_s
    if is_text(gsl_fsw_pre) then
      if bounded_text_length(gsl_fsw_pre, max_sanitize_ingress_chars_value()) <= max_sanitize_ingress_chars_value() then
        set gsl_fsw_pre to strip_leading_unattached(gsl_fsw_pre)
      end
    end
    let gsl_fsw_w = coerce_text_limited(gsl_fsw_pre, max_label_chars_value())
    give strip_leading_unattached(gsl_fsw_w)
  end

  to sanitize_ascii_fast(gsl_72af_s, gsl_72af_lim)
    if not (is_text(gsl_72af_s)) or not (is_whole_number(gsl_72af_lim)) then
      give {ok: no, text: ""}
    end
    let gsl_72af_lim_n = strict_whole_limit(gsl_72af_lim, max_label_chars_value())
    if gsl_72af_lim_n <= 0 then
      give {ok: yes, text: ""}
    end
    let gsl_72af_in_cap = max_sanitize_ingress_chars_value()
    if bounded_text_length(gsl_72af_s, gsl_72af_in_cap) > gsl_72af_in_cap then
      give {ok: no, text: ""}
    end
    let gsl_72af_w = fast_sanitize_window(gsl_72af_s)
    let gsl_72af_wlen = length of gsl_72af_w
    let gsl_72af_out = []
    let gsl_72af_used = 0
    let gsl_72af_off = 0
    while gsl_72af_off < gsl_72af_wlen
      let gsl_72af_take = gsl_72af_wlen - gsl_72af_off
      if gsl_72af_take > 65536 then
        set gsl_72af_take to 65536
      end
      let gsl_72af_b = bytes.from_text(text.slice(gsl_72af_w, gsl_72af_off, gsl_72af_take))
      let gsl_72af_n = length of gsl_72af_b
      let gsl_72af_pos = 0
      while gsl_72af_pos < gsl_72af_n
        let gsl_72af_b0 = gsl_72af_b[gsl_72af_pos]
        if gsl_72af_b0 >= 128 then
          give {ok: no, text: ""}
        end
        if gsl_72af_b0 >= 32 and gsl_72af_b0 <= 126 then
          if gsl_72af_used < gsl_72af_lim_n then
            set gsl_72af_out to push(gsl_72af_out, gsl_72af_b0)
            set gsl_72af_used to gsl_72af_used + 1
          end
          set gsl_72af_pos to gsl_72af_pos + 1
        else
          if gsl_72af_b0 == 27 then
            let gsl_72af_esc = ascii_escape_skip_bytes(gsl_72af_b, gsl_72af_n, gsl_72af_pos)
            if not gsl_72af_esc.ascii or not gsl_72af_esc.complete then
              give {ok: no, text: ""}
            end
            if gsl_72af_esc.stop <= gsl_72af_pos then
              give {ok: no, text: ""}
            end
            set gsl_72af_pos to gsl_72af_esc.stop
          else
            if gsl_72af_b0 == 9 or gsl_72af_b0 == 10 or gsl_72af_b0 == 13 then
              if gsl_72af_used < gsl_72af_lim_n then
                set gsl_72af_out to push(gsl_72af_out, 32)
                set gsl_72af_used to gsl_72af_used + 1
              end
            end
            set gsl_72af_pos to gsl_72af_pos + 1
          end
        end
      end
      set gsl_72af_off to gsl_72af_off + gsl_72af_take
    end
    give {ok: yes, text: bytes.text(gsl_72af_out)}
  end

  to sanitize_controls_ascii_fast(gsl_72ca_s, gsl_72ca_lim)
    // Chunked fast path for strings whose only non-printable content is
    // strippable C0/C1 controls, complete ANSI/C1 escapes, and forbidden
    // format controls, with printable ASCII and mapped whitespace as output.
    // Anything incomplete or outside that grammar returns ok: no so callers
    // fall back to the full grapheme-aware slow path.
    if not (is_text(gsl_72ca_s)) or not (is_whole_number(gsl_72ca_lim)) then
      give {ok: no, text: ""}
    end
    let gsl_72ca_lim_n = strict_whole_limit(gsl_72ca_lim, max_label_chars_value())
    if gsl_72ca_lim_n <= 0 then
      give {ok: yes, text: ""}
    end
    let gsl_72ca_in_cap = max_sanitize_ingress_chars_value()
    if bounded_text_length(gsl_72ca_s, gsl_72ca_in_cap) > gsl_72ca_in_cap then
      give {ok: no, text: ""}
    end
    let gsl_72ca_w = fast_sanitize_window(gsl_72ca_s)
    let gsl_72ca_wlen = length of gsl_72ca_w
    let gsl_72ca_out = []
    let gsl_72ca_used = 0
    let gsl_72ca_off = 0
    while gsl_72ca_off < gsl_72ca_wlen
      let gsl_72ca_take = gsl_72ca_wlen - gsl_72ca_off
      if gsl_72ca_take > 65536 then
        set gsl_72ca_take to 65536
      end
      let gsl_72ca_b = bytes.from_text(text.slice(gsl_72ca_w, gsl_72ca_off, gsl_72ca_take))
      let gsl_72ca_n = length of gsl_72ca_b
      let gsl_72ca_pos = 0
      while gsl_72ca_pos < gsl_72ca_n
        let gsl_72ca_b0 = gsl_72ca_b[gsl_72ca_pos]
        if gsl_72ca_b0 >= 32 and gsl_72ca_b0 <= 126 then
          if gsl_72ca_used < gsl_72ca_lim_n then
            set gsl_72ca_out to push(gsl_72ca_out, gsl_72ca_b0)
            set gsl_72ca_used to gsl_72ca_used + 1
          end
          set gsl_72ca_pos to gsl_72ca_pos + 1
        else
          if gsl_72ca_b0 < 128 then
            if gsl_72ca_b0 == 27 then
              let gsl_72ca_esc = ascii_escape_skip_bytes(gsl_72ca_b, gsl_72ca_n, gsl_72ca_pos)
              if not gsl_72ca_esc.ascii or not gsl_72ca_esc.complete then
                give {ok: no, text: ""}
              end
              if gsl_72ca_esc.stop <= gsl_72ca_pos then
                give {ok: no, text: ""}
              end
              set gsl_72ca_pos to gsl_72ca_esc.stop
            else
              if gsl_72ca_b0 == 9 or gsl_72ca_b0 == 10 or gsl_72ca_b0 == 13 then
                if gsl_72ca_used < gsl_72ca_lim_n then
                  set gsl_72ca_out to push(gsl_72ca_out, 32)
                  set gsl_72ca_used to gsl_72ca_used + 1
                end
              end
              set gsl_72ca_pos to gsl_72ca_pos + 1
            end
          else
            let gsl_72ca_dec = utf8_decode_fast(gsl_72ca_b, gsl_72ca_n, gsl_72ca_pos)
            let gsl_72ca_st = gsl_72ca_dec.step
            if gsl_72ca_st <= 0 then
              give {ok: no, text: ""}
            end
            let gsl_72ca_cp = gsl_72ca_dec.cp
            if gsl_72ca_cp == 133 or gsl_72ca_cp == 8232 or gsl_72ca_cp == 8233 then
              if gsl_72ca_used < gsl_72ca_lim_n then
                set gsl_72ca_out to push(gsl_72ca_out, 32)
                set gsl_72ca_used to gsl_72ca_used + 1
              end
              set gsl_72ca_pos to gsl_72ca_pos + gsl_72ca_st
            else
              if gsl_72ca_cp == 144 or gsl_72ca_cp == 152 or gsl_72ca_cp == 155 or gsl_72ca_cp == 157 or gsl_72ca_cp == 158 or gsl_72ca_cp == 159 then
                let gsl_72ca_c1 = skip_c1_escape_bytes(gsl_72ca_b, gsl_72ca_n, gsl_72ca_pos, gsl_72ca_cp, gsl_72ca_st)
                if not gsl_72ca_c1.complete or gsl_72ca_c1.stop <= gsl_72ca_pos then
                  give {ok: no, text: ""}
                end
                set gsl_72ca_pos to gsl_72ca_c1.stop
              else
                if gsl_72ca_cp >= 128 and gsl_72ca_cp <= 159 then
                  set gsl_72ca_pos to gsl_72ca_pos + gsl_72ca_st
                else
                  if is_forbidden_codepoint(gsl_72ca_cp) then
                    set gsl_72ca_pos to gsl_72ca_pos + gsl_72ca_st
                  else
                    give {ok: no, text: ""}
                  end
                end
              end
            end
          end
        end
      end
      set gsl_72ca_off to gsl_72ca_off + gsl_72ca_take
    end
    give {ok: yes, text: bytes.text(gsl_72ca_out)}
  end

  to sanitize_ascii_marks_fast(gsl_72am_s, gsl_72am_lim)
    if not (is_text(gsl_72am_s)) or not (is_whole_number(gsl_72am_lim)) then
      give {ok: no, text: ""}
    end
    let gsl_72am_lim_n = strict_whole_limit(gsl_72am_lim, max_label_chars_value())
    if gsl_72am_lim_n <= 0 then
      give {ok: yes, text: ""}
    end
    let gsl_72am_in_cap = max_sanitize_ingress_chars_value()
    if bounded_text_length(gsl_72am_s, gsl_72am_in_cap) > gsl_72am_in_cap then
      give {ok: no, text: ""}
    end
    let gsl_72am_pre = coerce_text_limited(gsl_72am_s, max_label_chars_value())
    let gsl_72am_w = strip_leading_unattached(gsl_72am_pre)
    let gsl_72am_pre_len = length of gsl_72am_pre
    let gsl_72am_wlen = length of gsl_72am_w
    // strip_leading_unattached can remove denied default-ignorable marks
    // (e.g. U+17B4..U+17B5, U+180B..U+180F) that are also cluster marks.
    // Inspect that stripped prefix so the fast path always fails closed on
    // forbidden codepoints and lets the canonical sanitizer handle them.
    if gsl_72am_wlen < gsl_72am_pre_len then
      let gsl_72am_stripped = text.slice(gsl_72am_pre, 0, gsl_72am_pre_len - gsl_72am_wlen)
      let gsl_72am_sb = bytes.from_text(gsl_72am_stripped)
      let gsl_72am_sn = length of gsl_72am_sb
      let gsl_72am_sp = 0
      while gsl_72am_sp < gsl_72am_sn
        let gsl_72am_sstep = utf8_char_step(gsl_72am_sb, gsl_72am_sn, gsl_72am_sp)
        if gsl_72am_sstep <= 0 then
          give {ok: no, text: ""}
        end
        let gsl_72am_scp = codepoint_from_bytes(gsl_72am_sb, gsl_72am_sp, gsl_72am_sstep)
        if is_forbidden_codepoint(gsl_72am_scp) then
          give {ok: no, text: ""}
        end
        set gsl_72am_sp to gsl_72am_sp + gsl_72am_sstep
      end
    end
    let gsl_72am_marks = 0
    let gsl_72am_needs_filter = no
    // Pass 1: chunked validation and mark-run counting (runs carry across
    // chunk boundaries so a run straddling 65536 characters is capped).
    let gsl_72am_off = 0
    while gsl_72am_off < gsl_72am_wlen
      let gsl_72am_take = gsl_72am_wlen - gsl_72am_off
      if gsl_72am_take > 65536 then
        set gsl_72am_take to 65536
      end
      let gsl_72am_b = bytes.from_text(text.slice(gsl_72am_w, gsl_72am_off, gsl_72am_take))
      let gsl_72am_n = length of gsl_72am_b
      let gsl_72am_pos = 0
      while gsl_72am_pos < gsl_72am_n
        let gsl_72am_b0 = gsl_72am_b[gsl_72am_pos]
        if gsl_72am_b0 >= 32 and gsl_72am_b0 <= 126 then
          set gsl_72am_marks to 0
          set gsl_72am_pos to gsl_72am_pos + 1
        else
          if gsl_72am_b0 < 128 then
            give {ok: no, text: ""}
          end
          let gsl_72am_st = 1
          let gsl_72am_cp = 0
          if gsl_72am_b0 >= 194 and gsl_72am_b0 <= 223 then
            if gsl_72am_pos + 1 >= gsl_72am_n then
              give {ok: no, text: ""}
            end
            let gsl_72am_c1 = gsl_72am_b[gsl_72am_pos + 1]
            if gsl_72am_c1 < 128 or gsl_72am_c1 > 191 then
              give {ok: no, text: ""}
            end
            set gsl_72am_st to 2
            set gsl_72am_cp to (gsl_72am_b0 - 192) * 64 + (gsl_72am_c1 - 128)
          else
            if gsl_72am_b0 >= 224 and gsl_72am_b0 <= 239 then
              if gsl_72am_pos + 2 >= gsl_72am_n then
                give {ok: no, text: ""}
              end
              let gsl_72am_c1 = gsl_72am_b[gsl_72am_pos + 1]
              let gsl_72am_c2 = gsl_72am_b[gsl_72am_pos + 2]
              if gsl_72am_c1 < 128 or gsl_72am_c1 > 191 or gsl_72am_c2 < 128 or gsl_72am_c2 > 191 then
                give {ok: no, text: ""}
              end
              if (gsl_72am_b0 == 224 and gsl_72am_c1 < 160) or (gsl_72am_b0 == 237 and gsl_72am_c1 > 159) then
                give {ok: no, text: ""}
              end
              set gsl_72am_st to 3
              set gsl_72am_cp to (gsl_72am_b0 - 224) * 4096 + (gsl_72am_c1 - 128) * 64 + (gsl_72am_c2 - 128)
            else
              if gsl_72am_b0 >= 240 and gsl_72am_b0 <= 244 then
                if gsl_72am_pos + 3 >= gsl_72am_n then
                  give {ok: no, text: ""}
                end
                let gsl_72am_c1 = gsl_72am_b[gsl_72am_pos + 1]
                let gsl_72am_c2 = gsl_72am_b[gsl_72am_pos + 2]
                let gsl_72am_c3 = gsl_72am_b[gsl_72am_pos + 3]
                if gsl_72am_c1 < 128 or gsl_72am_c1 > 191 or gsl_72am_c2 < 128 or gsl_72am_c2 > 191 or gsl_72am_c3 < 128 or gsl_72am_c3 > 191 then
                  give {ok: no, text: ""}
                end
                if (gsl_72am_b0 == 240 and gsl_72am_c1 < 144) or (gsl_72am_b0 == 244 and gsl_72am_c1 > 143) then
                  give {ok: no, text: ""}
                end
                set gsl_72am_st to 4
                set gsl_72am_cp to (gsl_72am_b0 - 240) * 262144 + (gsl_72am_c1 - 128) * 4096 + (gsl_72am_c2 - 128) * 64 + (gsl_72am_c3 - 128)
              else
                give {ok: no, text: ""}
              end
            end
          end
          if not (gsl_72am_cp >= 768 and gsl_72am_cp <= 879 and gsl_72am_cp != 847) then
            if is_forbidden_codepoint(gsl_72am_cp) then
              give {ok: no, text: ""}
            end
            if gsl_72am_cp == 1757 or (gsl_72am_cp >= 917760 and gsl_72am_cp <= 918015) then
              give {ok: no, text: ""}
            end
            if not (is_cluster_mark_codepoint(gsl_72am_cp)) then
              give {ok: no, text: ""}
            end
          end
          set gsl_72am_marks to gsl_72am_marks + 1
          if gsl_72am_marks > max_combining_marks_value() then
            set gsl_72am_needs_filter to yes
          end
          set gsl_72am_pos to gsl_72am_pos + gsl_72am_st
        end
      end
      set gsl_72am_off to gsl_72am_off + gsl_72am_take
    end
    if not gsl_72am_needs_filter then
      give {ok: yes, text: trim_text_chars(gsl_72am_w, gsl_72am_lim_n)}
    end
    // Pass 2: drop combining marks beyond the per-cluster cap in chunks.
    let gsl_72am_out = []
    let gsl_72am_marks2 = 0
    let gsl_72am_off2 = 0
    while gsl_72am_off2 < gsl_72am_wlen
      let gsl_72am_take2 = gsl_72am_wlen - gsl_72am_off2
      if gsl_72am_take2 > 65536 then
        set gsl_72am_take2 to 65536
      end
      let gsl_72am_b2 = bytes.from_text(text.slice(gsl_72am_w, gsl_72am_off2, gsl_72am_take2))
      let gsl_72am_n2 = length of gsl_72am_b2
      let gsl_72am_pos2 = 0
      while gsl_72am_pos2 < gsl_72am_n2
        let gsl_72am_q0 = gsl_72am_b2[gsl_72am_pos2]
        if gsl_72am_q0 >= 32 and gsl_72am_q0 <= 126 then
          set gsl_72am_out to push(gsl_72am_out, gsl_72am_q0)
          set gsl_72am_marks2 to 0
          set gsl_72am_pos2 to gsl_72am_pos2 + 1
        else
          let gsl_72am_qst = 2
          if gsl_72am_q0 >= 224 then
            if gsl_72am_q0 >= 240 then
              set gsl_72am_qst to 4
            else
              set gsl_72am_qst to 3
            end
          end
          set gsl_72am_marks2 to gsl_72am_marks2 + 1
          if gsl_72am_marks2 <= max_combining_marks_value() then
            let gsl_72am_qj = 0
            while gsl_72am_qj < gsl_72am_qst
              set gsl_72am_out to push(gsl_72am_out, gsl_72am_b2[gsl_72am_pos2 + gsl_72am_qj])
              set gsl_72am_qj to gsl_72am_qj + 1
            end
          end
          set gsl_72am_pos2 to gsl_72am_pos2 + gsl_72am_qst
        end
      end
      set gsl_72am_off2 to gsl_72am_off2 + gsl_72am_take2
    end
    give {ok: yes, text: trim_text_chars(bytes.text(gsl_72am_out), gsl_72am_lim_n)}
  end

  to is_unattached_stripped_codepoint(gsl_us_cp)
    if is_cluster_mark_codepoint(gsl_us_cp) or gsl_us_cp == 8205 then
      give yes
    end
    if is_zero_width_codepoint(gsl_us_cp) and not (is_forbidden_codepoint(gsl_us_cp)) then
      give yes
    end
    give no
  end

  to strip_leading_unattached(gsl_72su_s)
    // Drop leading combining/zero-width codepoints that have no base
    // character to attach to. Uses the shared UTF-8 decoder so malformed
    // sequences are never skipped as text.
    if not (is_text(gsl_72su_s)) then
      give gsl_72su_s
    end
    let gsl_72su_len = length of gsl_72su_s
    if gsl_72su_len <= 0 then
      give gsl_72su_s
    end
    let gsl_72su_b = bytes.from_text(gsl_72su_s)
    let gsl_72su_n = length of gsl_72su_b
    let gsl_72su_pos = 0
    let gsl_72su_chars = 0
    let gsl_72su_changed = no
    // Native fast path for unattached floods: collapse homogeneous runs and
    // short repeating dropped units via bounded native prefix probes instead
    // of visiting every codepoint.
    let gsl_72su_fast = yes
    while gsl_72su_fast and gsl_72su_chars < gsl_72su_len
      set gsl_72su_fast to no
      let gsl_72su_fch = text.slice(gsl_72su_s, gsl_72su_chars, 1)
      if length of gsl_72su_fch > 0 then
        let gsl_72su_fcp = codepoint_from_char(gsl_72su_fch)
        if is_unattached_stripped_codepoint(gsl_72su_fcp) then
          let gsl_72su_rem = gsl_72su_len - gsl_72su_chars
          let gsl_72su_cap = gsl_72su_rem
          if gsl_72su_cap > max_sanitize_scan_chars_value() then
            set gsl_72su_cap to max_sanitize_scan_chars_value()
          end
          // Redblue evaluates both sides of `and` eagerly, so guard the
          // lookahead slice before referencing the next character.
          let gsl_72su_next = ""
          if gsl_72su_chars + 1 < gsl_72su_len then
            set gsl_72su_next to text.slice(gsl_72su_s, gsl_72su_chars + 1, 1)
          end
          let gsl_72su_run = 0
          if gsl_72su_rem > 1 and gsl_72su_next == gsl_72su_fch then
            set gsl_72su_run to same_char_prefix_len_at(gsl_72su_s, gsl_72su_chars, gsl_72su_fch, gsl_72su_cap)
          else
            if gsl_72su_rem > 2 then
              set gsl_72su_run to dropped_periodic_prefix_len(gsl_72su_s, gsl_72su_chars, gsl_72su_len, gsl_72su_cap, no)
            end
          end
          if gsl_72su_run > 1 then
            let gsl_72su_fb = bytes.from_text(gsl_72su_fch)
            if gsl_72su_run == gsl_72su_cap and gsl_72su_rem >= gsl_72su_run and text.slice(gsl_72su_s, gsl_72su_chars, gsl_72su_run) == repeat_text_chars(gsl_72su_fch, gsl_72su_run) then
              set gsl_72su_pos to gsl_72su_pos + gsl_72su_run * (length of gsl_72su_fb)
            else
              set gsl_72su_pos to gsl_72su_pos + (length of bytes.from_text(text.slice(gsl_72su_s, gsl_72su_chars, gsl_72su_run)))
            end
            set gsl_72su_chars to gsl_72su_chars + gsl_72su_run
            set gsl_72su_changed to yes
            if gsl_72su_chars < gsl_72su_len then
              set gsl_72su_fast to yes
            end
          end
        end
      end
    end
    while gsl_72su_pos < gsl_72su_n
      let gsl_72su_st = utf8_char_step(gsl_72su_b, gsl_72su_n, gsl_72su_pos)
      if gsl_72su_st == 0 then
        break
      end
      let gsl_72su_cp = codepoint_from_bytes(gsl_72su_b, gsl_72su_pos, gsl_72su_st)
      if not (is_unattached_stripped_codepoint(gsl_72su_cp)) then
        break
      end
      set gsl_72su_pos to gsl_72su_pos + gsl_72su_st
      set gsl_72su_chars to gsl_72su_chars + 1
      set gsl_72su_changed to yes
    end
    if not gsl_72su_changed then
      give gsl_72su_s
    end
    if gsl_72su_chars >= gsl_72su_len then
      give ""
    end
    give text.slice(gsl_72su_s, gsl_72su_chars, gsl_72su_len - gsl_72su_chars)
  end

  to empty_cluster_state()
    give {mark_run: 0, cluster_cps: 0, prev_cp: -1, ri_run: 0, hangul: 0, has_base: no}
  end

  to is_hangul_l_codepoint(gsl_hcl_cp)
    if gsl_hcl_cp >= 4352 and gsl_hcl_cp <= 4447 then
      give yes
    end
    if gsl_hcl_cp >= 43360 and gsl_hcl_cp <= 43388 then
      give yes
    end
    give no
  end

  to is_hangul_v_codepoint(gsl_hcv_cp)
    if gsl_hcv_cp >= 4448 and gsl_hcv_cp <= 4519 then
      give yes
    end
    if gsl_hcv_cp >= 55216 and gsl_hcv_cp <= 55238 then
      give yes
    end
    give no
  end

  to is_hangul_t_codepoint(gsl_hct_cp)
    if gsl_hct_cp >= 4520 and gsl_hct_cp <= 4607 then
      give yes
    end
    if gsl_hct_cp >= 55243 and gsl_hct_cp <= 55287 then
      give yes
    end
    give no
  end

  to hangul_category_for_codepoint(gsl_hcc_cp)
    if is_hangul_l_codepoint(gsl_hcc_cp) then
      give 1
    end
    if is_hangul_v_codepoint(gsl_hcc_cp) then
      give 2
    end
    if is_hangul_t_codepoint(gsl_hcc_cp) then
      give 3
    end
    if gsl_hcc_cp >= 44032 and gsl_hcc_cp <= 55203 then
      if (gsl_hcc_cp - 44032) % 28 == 0 then
        give 4
      end
      give 5
    end
    give 0
  end

  to hangul_continues_cluster(gsl_hcn_prev, gsl_hcn_cp)
    let gsl_hcn_cat = hangul_category_for_codepoint(gsl_hcn_cp)
    if gsl_hcn_cat == 0 then
      give no
    end
    if gsl_hcn_prev == 1 then
      if gsl_hcn_cat == 1 or gsl_hcn_cat == 2 or gsl_hcn_cat == 4 or gsl_hcn_cat == 5 then
        give yes
      end
    end
    if gsl_hcn_prev == 2 then
      if gsl_hcn_cat == 2 or gsl_hcn_cat == 3 then
        give yes
      end
    end
    if gsl_hcn_prev == 3 then
      if gsl_hcn_cat == 3 then
        give yes
      end
    end
    if gsl_hcn_prev == 4 then
      if gsl_hcn_cat == 2 or gsl_hcn_cat == 3 then
        give yes
      end
    end
    if gsl_hcn_prev == 5 then
      if gsl_hcn_cat == 3 then
        give yes
      end
    end
    give no
  end

  to codepoint_extends_cluster(gsl_cec_prev, gsl_cec_ri, gsl_cec_hangul, gsl_cec_cp)
    if is_cluster_mark_codepoint(gsl_cec_cp) then
      give yes
    end
    if gsl_cec_cp == 8205 or gsl_cec_cp == 8419 then
      give yes
    end
    if gsl_cec_prev == 8205 then
      give yes
    end
    if is_regional_indicator_codepoint(gsl_cec_cp) and gsl_cec_ri > 0 and gsl_cec_ri % 2 == 1 then
      give yes
    end
    if hangul_continues_cluster(gsl_cec_hangul, gsl_cec_cp) then
      give yes
    end
    give no
  end

  to tail_cluster_state(gsl_tcs_s)
    let gsl_tcs_cluster = 0
    let gsl_tcs_marks = 0
    let gsl_tcs_prev = -1
    let gsl_tcs_ri = 0
    let gsl_tcs_hangul = 0
    let gsl_tcs_has_base = no
    if not (is_text(gsl_tcs_s)) then
      give {mark_run: 0, cluster_cps: 0, prev_cp: -1, ri_run: 0, hangul: 0, has_base: no}
    end
    // Only the tail cluster is relevant to chunk carry-over state. Clusters
    // are capped at 64 codepoints, so scanning a bounded suffix avoids
    // re-walking the entire accumulated output on every streamed chunk.
    let gsl_tcs_win = max_grapheme_cluster_codepoints_value() * 2 + 2
    let gsl_tcs_src = gsl_tcs_s
    let gsl_tcs_len = length of gsl_tcs_src
    if gsl_tcs_len > gsl_tcs_win then
      set gsl_tcs_src to text.slice(gsl_tcs_src, gsl_tcs_len - gsl_tcs_win, gsl_tcs_win)
    end
    let gsl_tcs_b = bytes.from_text(gsl_tcs_src)
    let gsl_tcs_bn = length of gsl_tcs_b
    let gsl_tcs_pos = 0
    while gsl_tcs_pos < gsl_tcs_bn
      let gsl_tcs_st = utf8_char_step(gsl_tcs_b, gsl_tcs_bn, gsl_tcs_pos)
      if gsl_tcs_st <= 0 then
        set gsl_tcs_pos to gsl_tcs_pos + 1
      else
        let gsl_tcs_cp = codepoint_from_bytes(gsl_tcs_b, gsl_tcs_pos, gsl_tcs_st)
        let gsl_tcs_cont = no
        if gsl_tcs_cluster > 0 and codepoint_extends_cluster(gsl_tcs_prev, gsl_tcs_ri, gsl_tcs_hangul, gsl_tcs_cp) then
          set gsl_tcs_cont to yes
        end
        if gsl_tcs_cont then
          set gsl_tcs_cluster to gsl_tcs_cluster + 1
        else
          set gsl_tcs_cluster to 1
          set gsl_tcs_ri to 0
          set gsl_tcs_hangul to 0
        end
        if is_cluster_mark_codepoint(gsl_tcs_cp) then
          set gsl_tcs_marks to gsl_tcs_marks + 1
        else
          set gsl_tcs_marks to 0
        end
        if is_regional_indicator_codepoint(gsl_tcs_cp) then
          set gsl_tcs_ri to gsl_tcs_ri + 1
        else
          set gsl_tcs_ri to 0
        end
        let gsl_tcs_hcat = hangul_category_for_codepoint(gsl_tcs_cp)
        if gsl_tcs_hcat > 0 then
          set gsl_tcs_hangul to gsl_tcs_hcat
        else
          if not (is_cluster_mark_codepoint(gsl_tcs_cp)) and gsl_tcs_cp != 8205 then
            set gsl_tcs_hangul to 0
          end
        end
        set gsl_tcs_prev to gsl_tcs_cp
        set gsl_tcs_has_base to yes
        set gsl_tcs_pos to gsl_tcs_pos + gsl_tcs_st
      end
    end
    give {mark_run: gsl_tcs_marks, cluster_cps: gsl_tcs_cluster, prev_cp: gsl_tcs_prev, ri_run: gsl_tcs_ri, hangul: gsl_tcs_hangul, has_base: gsl_tcs_has_base}
  end

  to sanitize_limited_once(gsl_72_value, gsl_72_limit, gsl_72_allow_attached)
    give sanitize_limited_once_carry(gsl_72_value, gsl_72_limit, gsl_72_allow_attached, empty_cluster_state(), yes)
  end

  to sanitize_limited_once_slow(gsl_72_value, gsl_72_limit, gsl_72_allow_attached)
    // Canonical slow-path reference used by differential tests to prove every
    // fast path agrees byte-for-byte with the full sanitizer.
    give sanitize_limited_once_carry(gsl_72_value, gsl_72_limit, gsl_72_allow_attached, empty_cluster_state(), no)
  end

  to sanitize_limited_once_carry(gsl_72_value, gsl_72_limit, gsl_72_allow_attached, gsl_72_state, gsl_72_use_fast)
    let gsl_72_lim = clamp_whole(gsl_72_limit, 0, 0, max_label_chars_value())
    if gsl_72_lim <= 0 then
      give ""
    end
    let gsl_72_carry_active = no
    if gsl_72_allow_attached or gsl_72_state.cluster_cps > 0 or gsl_72_state.mark_run > 0 or gsl_72_state.has_base then
      set gsl_72_carry_active to yes
    end
    // Scan a bounded prefix beyond the final output budget so a long run of
    // stripped controls cannot erase visible text that follows it. Multi-chunk
    // inputs are handled by sanitize_limited below.
    let gsl_72_scan_lim = max_label_chars_value()
    let gsl_72_pre = gsl_72_value
    if not gsl_72_allow_attached and is_text(gsl_72_pre) then
      if bounded_text_length(gsl_72_pre, max_sanitize_ingress_chars_value()) <= max_sanitize_ingress_chars_value() then
        set gsl_72_pre to strip_leading_unattached(gsl_72_pre)
      end
    end
    let gsl_72_s = coerce_text_limited(gsl_72_pre, gsl_72_scan_lim)
    if not gsl_72_allow_attached then
      set gsl_72_s to strip_leading_unattached(gsl_72_s)
    end
    if not gsl_72_carry_active and gsl_72_use_fast then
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
    end
    set gsl_72_s to repair_utf8_text(gsl_72_s)
    if not gsl_72_allow_attached then
      set gsl_72_s to strip_leading_unattached(gsl_72_s)
    end
    if not gsl_72_carry_active and is_printable_ascii_text(gsl_72_s) then
      give trim_text_chars(gsl_72_s, gsl_72_lim)
    end
    let gsl_72_buf = bytes.from_text(gsl_72_s)
    let gsl_72_bn = length of gsl_72_buf
    let gsl_72_cps = []
    let gsl_72_bstart = []
    let gsl_72_bstep = []
    let gsl_72_bpos = 0
    while gsl_72_bpos < gsl_72_bn
      let gsl_72_b0 = gsl_72_buf[gsl_72_bpos]
      if gsl_72_b0 >= 0 and gsl_72_b0 < 128 then
        set gsl_72_cps to push(gsl_72_cps, gsl_72_b0)
        set gsl_72_bstart to push(gsl_72_bstart, gsl_72_bpos)
        set gsl_72_bstep to push(gsl_72_bstep, 1)
        set gsl_72_bpos to gsl_72_bpos + 1
      else
        // Text has already been repaired/validated above, so decode inline
        // from the validated byte buffer without per-codepoint guard calls.
        let gsl_72_st = 1
        let gsl_72_cp = 0
        if gsl_72_b0 < 224 then
          set gsl_72_st to 2
          set gsl_72_cp to (gsl_72_b0 - 192) * 64 + (gsl_72_buf[gsl_72_bpos + 1] - 128)
        else
          if gsl_72_b0 < 240 then
            set gsl_72_st to 3
            set gsl_72_cp to (gsl_72_b0 - 224) * 4096 + (gsl_72_buf[gsl_72_bpos + 1] - 128) * 64 + (gsl_72_buf[gsl_72_bpos + 2] - 128)
          else
            set gsl_72_st to 4
            set gsl_72_cp to (gsl_72_b0 - 240) * 262144 + (gsl_72_buf[gsl_72_bpos + 1] - 128) * 4096 + (gsl_72_buf[gsl_72_bpos + 2] - 128) * 64 + (gsl_72_buf[gsl_72_bpos + 3] - 128)
          end
        end
        set gsl_72_cps to push(gsl_72_cps, gsl_72_cp)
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
    let gsl_72_mark_run = gsl_72_state.mark_run
    let gsl_72_cluster_cps = gsl_72_state.cluster_cps
    let gsl_72_prev_emit = gsl_72_state.prev_cp
    let gsl_72_ri_run = gsl_72_state.ri_run
    let gsl_72_hangul = gsl_72_state.hangul
    let gsl_72_has_base = gsl_72_state.has_base
    if gsl_72_allow_attached or gsl_72_cluster_cps > 0 then
      set gsl_72_has_base to yes
    end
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
            while gsl_72_i < gsl_72_n
              if gsl_72_cps[gsl_72_i] < 32 or gsl_72_cps[gsl_72_i] > 63 then
                break
              end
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
                while gsl_72_j < gsl_72_n
                  if gsl_72_cps[gsl_72_j] < 32 or gsl_72_cps[gsl_72_j] > 47 then
                    break
                  end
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
          while gsl_72_i < gsl_72_n
            if gsl_72_cps[gsl_72_i] < 32 or gsl_72_cps[gsl_72_i] > 63 then
              break
            end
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
                set gsl_72_has_base to yes
                set gsl_72_mark_run to 0
                set gsl_72_cluster_cps to 1
                set gsl_72_prev_emit to 32
                set gsl_72_ri_run to 0
                set gsl_72_hangul to 0
                set gsl_72_zwj_chain to 0
                set gsl_72_last_emoji to no
                set gsl_72_script_chain to 0
                set gsl_72_i to gsl_72_i + 1
              else
                if gsl_72_cp < 32 or gsl_72_cp == 127 then
                  set gsl_72_zwj_chain to 0
                  set gsl_72_last_emoji to no
                  set gsl_72_script_chain to 0
                  set gsl_72_i to gsl_72_i + 1
                else
                if (gsl_72_cp >= 32 and gsl_72_cp <= 126) or (gsl_72_cp >= 768 and gsl_72_cp <= 879 and gsl_72_cp != 847) then
                  // Printable ASCII and common combining-mark blocks never
                  // join, control, or change ZWJ state.
                  set gsl_72_zwj_chain to 0
                  set gsl_72_last_emoji to no
                  set gsl_72_script_chain to 0
                  set gsl_72_do_emit to yes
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
        end
      end
      if gsl_72_do_emit then
        let gsl_72_emit_cp = gsl_72_cps[gsl_72_emit_i]
        let gsl_72_emit_ok = yes
        let gsl_72_emit_continues = no
        let gsl_72_emit_is_mark = no
        if gsl_72_emit_cp > 126 then
          set gsl_72_emit_is_mark to is_cluster_mark_codepoint(gsl_72_emit_cp)
        end
        if gsl_72_cluster_cps > 0 then
          if gsl_72_emit_is_mark then
            set gsl_72_emit_continues to yes
          else
            if gsl_72_emit_cp >= 32 and gsl_72_emit_cp <= 126 then
              if gsl_72_prev_emit == 8205 then
                set gsl_72_emit_continues to yes
              end
            else
              if codepoint_extends_cluster(gsl_72_prev_emit, gsl_72_ri_run, gsl_72_hangul, gsl_72_emit_cp) then
                set gsl_72_emit_continues to yes
              end
            end
          end
        end
        let gsl_72_next_cps = 1
        if gsl_72_emit_continues then
          set gsl_72_next_cps to gsl_72_cluster_cps + 1
        end
        if gsl_72_emit_is_mark then
          if not gsl_72_has_base then
            set gsl_72_emit_ok to no
          end
          set gsl_72_mark_run to gsl_72_mark_run + 1
          if gsl_72_mark_run > max_combining_marks_value() then
            set gsl_72_emit_ok to no
          end
        else
          set gsl_72_mark_run to 0
          if gsl_72_emit_cp != 8205 then
            set gsl_72_has_base to yes
          end
        end
        if gsl_72_next_cps > max_grapheme_cluster_codepoints_value() then
          set gsl_72_emit_ok to no
        end
        if gsl_72_emit_ok then
          if gsl_72_emit_continues then
            set gsl_72_cluster_cps to gsl_72_cluster_cps + 1
          else
            set gsl_72_cluster_cps to 1
            set gsl_72_ri_run to 0
            set gsl_72_hangul to 0
          end
          if gsl_72_emit_is_mark then
            set gsl_72_ri_run to 0
          else
            if is_regional_indicator_codepoint(gsl_72_emit_cp) then
              set gsl_72_ri_run to gsl_72_ri_run + 1
            else
              set gsl_72_ri_run to 0
            end
            let gsl_72_hcat = hangul_category_for_codepoint(gsl_72_emit_cp)
            if gsl_72_hcat > 0 then
              set gsl_72_hangul to gsl_72_hcat
            else
              if gsl_72_emit_cp != 8205 then
                set gsl_72_hangul to 0
              end
            end
          end
          set gsl_72_prev_emit to gsl_72_emit_cp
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
    let gsl_72_result = trim_text_chars(gsl_72_out_text, gsl_72_lim)
    while length of gsl_72_result > 0
      let gsl_72_last_cp = codepoint_from_char(text.slice(gsl_72_result, (length of gsl_72_result) - 1, 1))
      if gsl_72_last_cp != 8205 then
        break
      end
      set gsl_72_result to text.slice(gsl_72_result, 0, (length of gsl_72_result) - 1)
    end
    give gsl_72_result
  end

  to is_regional_indicator_codepoint(gsl_72rb_cp)
    if gsl_72rb_cp >= 127462 and gsl_72rb_cp <= 127487 then
      give yes
    end
    give no
  end

  to codepoints_from_text(gsl_72cp_t)
    let gsl_72cp_b = bytes.from_text(gsl_72cp_t)
    let gsl_72cp_n = length of gsl_72cp_b
    let gsl_72cp_out = []
    let gsl_72cp_pos = 0
    while gsl_72cp_pos < gsl_72cp_n
      let gsl_72cp_b0 = gsl_72cp_b[gsl_72cp_pos]
      if gsl_72cp_b0 >= 0 and gsl_72cp_b0 < 128 then
        set gsl_72cp_out to push(gsl_72cp_out, gsl_72cp_b0)
        set gsl_72cp_pos to gsl_72cp_pos + 1
      else
        let gsl_72cp_dec = utf8_decode_fast(gsl_72cp_b, gsl_72cp_n, gsl_72cp_pos)
        if gsl_72cp_dec.step == 0 then
          set gsl_72cp_out to push(gsl_72cp_out, -1)
          set gsl_72cp_pos to gsl_72cp_pos + 1
        else
          set gsl_72cp_out to push(gsl_72cp_out, gsl_72cp_dec.cp)
          set gsl_72cp_pos to gsl_72cp_pos + gsl_72cp_dec.step
        end
      end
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
        while gsl_72ec_i < gsl_72ec_limit
          if gsl_72ec_cps[gsl_72ec_i] < 32 or gsl_72ec_cps[gsl_72ec_i] > 63 then
            break
          end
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
      while gsl_72ec_j < gsl_72ec_limit
        if gsl_72ec_cps[gsl_72ec_j] < 32 or gsl_72ec_cps[gsl_72ec_j] > 47 then
          break
        end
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
      while gsl_72ec_i < gsl_72ec_limit
        if gsl_72ec_cps[gsl_72ec_i] < 32 or gsl_72ec_cps[gsl_72ec_i] > 63 then
          break
        end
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
    // Collapse homogeneous windows natively instead of stepping through every
    // codepoint, so long repeated mark/ZWJ runs cannot make chunk planning O(n)
    // in the interpreter.
    if gsl_72t_take > 0 then
      let gsl_72t_fch = text.slice(gsl_72t_s, gsl_72t_pos, 1)
      if length of gsl_72t_fch > 0 then
        let gsl_72t_fcp = codepoint_from_char(gsl_72t_fch)
        let gsl_72t_fintro = gsl_72t_fcp == 27 or gsl_72t_fcp == 144 or gsl_72t_fcp == 152 or gsl_72t_fcp == 155 or gsl_72t_fcp == 157 or gsl_72t_fcp == 158 or gsl_72t_fcp == 159
        if not gsl_72t_fintro then
          let gsl_72t_fall = same_char_prefix_len_at(gsl_72t_s, gsl_72t_pos, gsl_72t_fch, gsl_72t_take + 1)
          if gsl_72t_fall == gsl_72t_take + 1 then
            if gsl_72t_fcp >= 127462 and gsl_72t_fcp <= 127487 and gsl_72t_take % 2 == 1 then
              give {take: gsl_72t_take - 1, drop_rest: no}
            end
            give {take: gsl_72t_take, drop_rest: no}
          end
        end
        // A printable base followed by a homogeneous ZWJ run: emit just the
        // base so the streaming skip can drop the redundant joiners wholesale.
        if gsl_72t_fcp >= 32 and gsl_72t_fcp <= 126 and gsl_72t_take > 1 then
          let gsl_72t_second = text.slice(gsl_72t_s, gsl_72t_pos + 1, 1)
          if gsl_72t_second == "\u200d" then
            let gsl_72t_zr = same_char_prefix_len_at(gsl_72t_s, gsl_72t_pos + 1, gsl_72t_second, gsl_72t_take)
            if gsl_72t_zr == gsl_72t_take then
              give {take: 1, drop_rest: no}
            end
          end
        end
      end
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
        if gsl_72t_ci + gsl_72t_eskip > gsl_72t_take then
          if gsl_72t_ci > 0 then
            // The escape would cross the chunk boundary: end the chunk
            // immediately before it so the next chunk scans it intact.
            give {take: gsl_72t_ci, drop_rest: no}
          end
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
        // Validate through the single shared UTF-8 decoder. This rejects
        // malformed continuation, overlong, surrogate, and >U+10FFFF forms
        // exactly like the codepoint slow path instead of trusting lead bytes.
        let gsl_72t_vst = utf8_char_step(gsl_72t_b, gsl_72t_bn, gsl_72t_bi)
        if gsl_72t_vst <= 0 then
          set gsl_72t_fallback to yes
          break
        end
        set gsl_72t_st to gsl_72t_vst
        let gsl_72t_cp = codepoint_from_bytes(gsl_72t_b, gsl_72t_bi, gsl_72t_vst)
        if gsl_72t_cp == 8205 then
          set gsl_72t_is_zwj to yes
        end
        if gsl_72t_cp >= 127462 and gsl_72t_cp <= 127487 then
          set gsl_72t_is_ri to yes
        end
        if gsl_72t_cp == 144 or gsl_72t_cp == 152 or gsl_72t_cp == 155 or gsl_72t_cp == 157 or gsl_72t_cp == 158 or gsl_72t_cp == 159 then
          set gsl_72t_is_intro to yes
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
        if gsl_72t_prev_zwj and gsl_72t_next_zwj then
          // Consecutive ZWJs are invalid joiners on both sides. End the chunk
          // before the trailing redundant ZWJ run when possible so the next
          // iteration can skip the whole run without per-codepoint scanning.
          let gsl_72t_zwj = "\u200d"
          let gsl_72t_zrun = same_char_suffix_len_at(gsl_72t_s, gsl_72t_pos, gsl_72t_take, gsl_72t_zwj)
          if gsl_72t_zrun >= gsl_72t_take then
            give {take: gsl_72t_take, drop_rest: no}
          end
          if gsl_72t_zrun < gsl_72t_take then
            give {take: gsl_72t_take - gsl_72t_zrun, drop_rest: no}
          end
        end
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

  to skip_c1_escape_bytes(gsl_scb_b, gsl_scb_n, gsl_scb_start, gsl_scb_intro, gsl_scb_st)
    let gsl_scb_i = gsl_scb_start + gsl_scb_st
    let gsl_scb_chars = 1
    if gsl_scb_intro == 155 then
      while gsl_scb_i < gsl_scb_n
        let gsl_scb_pst = utf8_char_step(gsl_scb_b, gsl_scb_n, gsl_scb_i)
        if gsl_scb_pst <= 0 then
          break
        end
        let gsl_scb_pcp = codepoint_from_bytes(gsl_scb_b, gsl_scb_i, gsl_scb_pst)
        if gsl_scb_pcp < 32 or gsl_scb_pcp > 63 then
          break
        end
        set gsl_scb_i to gsl_scb_i + gsl_scb_pst
        set gsl_scb_chars to gsl_scb_chars + 1
      end
      let gsl_scb_csi_done = no
      if gsl_scb_i < gsl_scb_n then
        let gsl_scb_fst = utf8_char_step(gsl_scb_b, gsl_scb_n, gsl_scb_i)
        if gsl_scb_fst > 0 then
          let gsl_scb_fcp = codepoint_from_bytes(gsl_scb_b, gsl_scb_i, gsl_scb_fst)
          if gsl_scb_fcp >= 64 and gsl_scb_fcp <= 126 then
            set gsl_scb_i to gsl_scb_i + gsl_scb_fst
            set gsl_scb_chars to gsl_scb_chars + 1
            set gsl_scb_csi_done to yes
          end
        end
      end
      give {stop: gsl_scb_i, chars: gsl_scb_chars, complete: gsl_scb_csi_done}
    end
    let gsl_scb_bel = no
    if gsl_scb_intro == 157 then
      set gsl_scb_bel to yes
    end
    while gsl_scb_i < gsl_scb_n
      let gsl_scb_tst = utf8_char_step(gsl_scb_b, gsl_scb_n, gsl_scb_i)
      if gsl_scb_tst <= 0 then
        set gsl_scb_i to gsl_scb_i + 1
        set gsl_scb_chars to gsl_scb_chars + 1
      else
        let gsl_scb_tcp = codepoint_from_bytes(gsl_scb_b, gsl_scb_i, gsl_scb_tst)
        if gsl_scb_bel and gsl_scb_tcp == 7 then
          set gsl_scb_i to gsl_scb_i + gsl_scb_tst
          set gsl_scb_chars to gsl_scb_chars + 1
          give {stop: gsl_scb_i, chars: gsl_scb_chars, complete: yes}
        end
        if gsl_scb_tcp == 156 then
          set gsl_scb_i to gsl_scb_i + gsl_scb_tst
          set gsl_scb_chars to gsl_scb_chars + 1
          give {stop: gsl_scb_i, chars: gsl_scb_chars, complete: yes}
        end
        if gsl_scb_tcp == 27 and gsl_scb_i + 1 < gsl_scb_n then
          if gsl_scb_b[gsl_scb_i + 1] == 92 then
            set gsl_scb_i to gsl_scb_i + 2
            set gsl_scb_chars to gsl_scb_chars + 2
            give {stop: gsl_scb_i, chars: gsl_scb_chars, complete: yes}
          end
        end
        set gsl_scb_i to gsl_scb_i + gsl_scb_tst
        set gsl_scb_chars to gsl_scb_chars + 1
      end
    end
    give {stop: gsl_scb_i, chars: gsl_scb_chars, complete: no}
  end

  to same_char_prefix_len_at(gsl_pc_s, gsl_pc_pos, gsl_pc_ch, gsl_pc_max)
    if not (is_text(gsl_pc_s)) then
      give 0
    end
    if not (is_text(gsl_pc_ch)) then
      give 0
    end
    if length of gsl_pc_ch != 1 then
      give 0
    end
    if not (is_finite_number(gsl_pc_pos)) then
      give 0
    end
    if not (is_finite_number(gsl_pc_max)) then
      give 0
    end
    if gsl_pc_pos != floor(gsl_pc_pos) or gsl_pc_max != floor(gsl_pc_max) then
      give 0
    end
    if gsl_pc_pos < 0 or gsl_pc_max <= 0 then
      give 0
    end
    let gsl_pc_start = floor(gsl_pc_pos)
    let gsl_pc_limit = floor(gsl_pc_max)
    let gsl_pc_total = length of gsl_pc_s
    if gsl_pc_start >= gsl_pc_total then
      give 0
    end
    if gsl_pc_limit > gsl_pc_total - gsl_pc_start then
      set gsl_pc_limit to gsl_pc_total - gsl_pc_start
    end
    if gsl_pc_limit <= 0 then
      give 0
    end
    let gsl_pc_seg = text.slice(gsl_pc_s, gsl_pc_start, gsl_pc_limit)
    if length of gsl_pc_seg <= 0 then
      give 0
    end
    // Use native replacement to locate the first differing character with a
    // logarithmic number of bounded slices instead of a per-character VM loop.
    if text.replace(gsl_pc_seg, gsl_pc_ch, "") == "" then
      give gsl_pc_limit
    end
    let gsl_pc_lo = 0
    let gsl_pc_hi = gsl_pc_limit
    while gsl_pc_lo < gsl_pc_hi
      let gsl_pc_mid = floor((gsl_pc_lo + gsl_pc_hi + 1) / 2)
      let gsl_pc_probe = text.slice(gsl_pc_seg, 0, gsl_pc_mid)
      if text.replace(gsl_pc_probe, gsl_pc_ch, "") == "" then
        set gsl_pc_lo to gsl_pc_mid
      else
        set gsl_pc_hi to gsl_pc_mid - 1
      end
    end
    give gsl_pc_lo
  end

  to same_char_prefix_len(gsl_pc_s, gsl_pc_ch, gsl_pc_max)
    give same_char_prefix_len_at(gsl_pc_s, 0, gsl_pc_ch, gsl_pc_max)
  end

  to is_always_dropped_leading_codepoint(gsl_adl_cp)
    if is_unattached_stripped_codepoint(gsl_adl_cp) then
      give yes
    end
    if not (is_forbidden_codepoint(gsl_adl_cp)) then
      give no
    end
    // Whitespace maps to a visible space; escape/C1 string introducers carry
    // payload that must be parsed by the escape-aware skipper.
    if gsl_adl_cp == 9 or gsl_adl_cp == 10 or gsl_adl_cp == 13 or gsl_adl_cp == 133 or gsl_adl_cp == 8232 or gsl_adl_cp == 8233 then
      give no
    end
    if gsl_adl_cp == 27 or gsl_adl_cp == 144 or gsl_adl_cp == 152 or gsl_adl_cp == 155 or gsl_adl_cp == 157 or gsl_adl_cp == 158 or gsl_adl_cp == 159 then
      give no
    end
    give yes
  end

  to stream_skip_leading_dropped_chars(gsl_sld_s, gsl_sld_pos, gsl_sld_total)
    // Skip a leading prefix of codepoints the canonical sanitizer always
    // drops while no visible base has been emitted (unattached marks/ZWJ,
    // variation/format selectors, and simple forbidden controls). Bounded per
    // call; the streaming loop re-invokes until content or input end.
    if gsl_sld_pos >= gsl_sld_total then
      give 0
    end
    let gsl_sld_first = text.slice(gsl_sld_s, gsl_sld_pos, 1)
    if length of gsl_sld_first <= 0 then
      give 0
    end
    let gsl_sld_fcp = codepoint_from_char(gsl_sld_first)
    if not (is_always_dropped_leading_codepoint(gsl_sld_fcp)) then
      give 0
    end
    let gsl_sld_rem = gsl_sld_total - gsl_sld_pos
    let gsl_sld_cap = gsl_sld_rem
    if gsl_sld_cap > max_sanitize_scan_chars_value() then
      set gsl_sld_cap to max_sanitize_scan_chars_value()
    end
    let gsl_sld_skipped = 0
    let gsl_sld_fast = yes
    while gsl_sld_fast and gsl_sld_skipped < gsl_sld_cap
      set gsl_sld_fast to no
      let gsl_sld_cur = gsl_sld_pos + gsl_sld_skipped
      if gsl_sld_cur < gsl_sld_total then
        let gsl_sld_ch = text.slice(gsl_sld_s, gsl_sld_cur, 1)
        if length of gsl_sld_ch > 0 then
          let gsl_sld_cp = codepoint_from_char(gsl_sld_ch)
          if is_always_dropped_leading_codepoint(gsl_sld_cp) then
            let gsl_sld_leftc = gsl_sld_cap - gsl_sld_skipped
            let gsl_sld_next = ""
            if gsl_sld_cur + 1 < gsl_sld_total then
              set gsl_sld_next to text.slice(gsl_sld_s, gsl_sld_cur + 1, 1)
            end
            let gsl_sld_run = 0
            if gsl_sld_leftc > 1 and gsl_sld_next == gsl_sld_ch then
              set gsl_sld_run to same_char_prefix_len_at(gsl_sld_s, gsl_sld_cur, gsl_sld_ch, gsl_sld_leftc)
            else
              if gsl_sld_leftc > 2 and gsl_sld_cur + 2 < gsl_sld_total then
                set gsl_sld_run to dropped_periodic_prefix_len(gsl_sld_s, gsl_sld_cur, gsl_sld_total, gsl_sld_leftc, yes)
              end
            end
            if gsl_sld_run > 1 then
              set gsl_sld_skipped to gsl_sld_skipped + gsl_sld_run
              if gsl_sld_skipped < gsl_sld_cap then
                set gsl_sld_fast to yes
              end
            end
          end
        end
      end
    end
    let gsl_sld_wcap = max_sanitize_stream_chars_value()
    let gsl_sld_scanning = yes
    while gsl_sld_scanning and gsl_sld_skipped < gsl_sld_cap
      let gsl_sld_take = gsl_sld_cap - gsl_sld_skipped
      let gsl_sld_left = gsl_sld_total - (gsl_sld_pos + gsl_sld_skipped)
      if gsl_sld_take > gsl_sld_left then
        set gsl_sld_take to gsl_sld_left
      end
      if gsl_sld_take > gsl_sld_wcap then
        set gsl_sld_take to gsl_sld_wcap
      end
      if gsl_sld_take <= 0 then
        set gsl_sld_scanning to no
      else
        let gsl_sld_b = bytes.from_text(text.slice(gsl_sld_s, gsl_sld_pos + gsl_sld_skipped, gsl_sld_take))
        let gsl_sld_bn = length of gsl_sld_b
        let gsl_sld_bi = 0
        let gsl_sld_bc = 0
        let gsl_sld_stop = no
        while gsl_sld_bi < gsl_sld_bn and not gsl_sld_stop
          let gsl_sld_st = utf8_char_step(gsl_sld_b, gsl_sld_bn, gsl_sld_bi)
          if gsl_sld_st <= 0 then
            set gsl_sld_stop to yes
          else
            let gsl_sld_cp = codepoint_from_bytes(gsl_sld_b, gsl_sld_bi, gsl_sld_st)
            if not (is_always_dropped_leading_codepoint(gsl_sld_cp)) then
              set gsl_sld_stop to yes
            else
              set gsl_sld_bi to gsl_sld_bi + gsl_sld_st
              set gsl_sld_bc to gsl_sld_bc + 1
            end
          end
        end
        if gsl_sld_bc <= 0 then
          set gsl_sld_scanning to no
        else
          set gsl_sld_skipped to gsl_sld_skipped + gsl_sld_bc
          if gsl_sld_stop or gsl_sld_bc < gsl_sld_take then
            set gsl_sld_scanning to no
          end
        end
      end
    end
    give gsl_sld_skipped
  end

  to stream_skip_redundant_zwj_chars(gsl_srz_s, gsl_srz_pos, gsl_srz_total)
    // In a run of consecutive ZWJs only the final one can ever be kept (for
    // a valid preceding emoji/script chain); all earlier joiners are dropped.
    if gsl_srz_pos + 1 >= gsl_srz_total then
      give 0
    end
    let gsl_srz_zwj = "\u200d"
    if text.slice(gsl_srz_s, gsl_srz_pos, 1) != gsl_srz_zwj then
      give 0
    end
    if text.slice(gsl_srz_s, gsl_srz_pos + 1, 1) != gsl_srz_zwj then
      give 0
    end
    let gsl_srz_cap = gsl_srz_total - gsl_srz_pos
    if gsl_srz_cap > max_sanitize_scan_chars_value() then
      set gsl_srz_cap to max_sanitize_scan_chars_value()
    end
    let gsl_srz_run = same_char_prefix_len_at(gsl_srz_s, gsl_srz_pos, gsl_srz_zwj, gsl_srz_cap)
    if gsl_srz_run <= 1 then
      give 0
    end
    give gsl_srz_run - 1
  end

  to repeat_text_chars(gsl_rtc_ch, gsl_rtc_count)
    let gsl_rtc_out = ""
    let gsl_rtc_chunk = gsl_rtc_ch
    let gsl_rtc_rem = gsl_rtc_count
    while gsl_rtc_rem > 0
      if gsl_rtc_rem % 2 == 1 then
        set gsl_rtc_out to gsl_rtc_out + gsl_rtc_chunk
      end
      set gsl_rtc_rem to floor(gsl_rtc_rem / 2)
      if gsl_rtc_rem > 0 then
        set gsl_rtc_chunk to gsl_rtc_chunk + gsl_rtc_chunk
      end
    end
    give gsl_rtc_out
  end

  to is_dropped_scan_codepoint(gsl_dsc_cp, gsl_dsc_forbidden)
    if is_unattached_stripped_codepoint(gsl_dsc_cp) then
      give yes
    end
    if gsl_dsc_forbidden and is_always_dropped_leading_codepoint(gsl_dsc_cp) then
      give yes
    end
    give no
  end

  to dropped_periodic_prefix_len(gsl_dpp_s, gsl_dpp_pos, gsl_dpp_total, gsl_dpp_cap, gsl_dpp_forbidden)
    // Collapse a short repeating dropped-codepoint unit (e.g. mixed mark/VS/ZWJ
    // bombs) with a logarithmic native slice comparison instead of per-codepoint
    // predicate calls.
    let gsl_dpp_rem = gsl_dpp_total - gsl_dpp_pos
    let gsl_dpp_lim = gsl_dpp_cap
    if gsl_dpp_lim > gsl_dpp_rem then
      set gsl_dpp_lim to gsl_dpp_rem
    end
    if gsl_dpp_lim < 2 then
      give 0
    end
    let gsl_dpp_first = text.slice(gsl_dpp_s, gsl_dpp_pos, 1)
    if length of gsl_dpp_first <= 0 then
      give 0
    end
    let gsl_dpp_p = 0
    let gsl_dpp_probe = 2
    let gsl_dpp_maxp = 64
    if gsl_dpp_maxp >= gsl_dpp_lim then
      set gsl_dpp_maxp to gsl_dpp_lim - 1
    end
    while gsl_dpp_probe <= gsl_dpp_maxp and gsl_dpp_p <= 0
      if text.slice(gsl_dpp_s, gsl_dpp_pos + gsl_dpp_probe, 1) == gsl_dpp_first then
        set gsl_dpp_p to gsl_dpp_probe
      end
      set gsl_dpp_probe to gsl_dpp_probe + 1
    end
    if gsl_dpp_p <= 0 then
      give 0
    end
    let gsl_dpp_unit = text.slice(gsl_dpp_s, gsl_dpp_pos, gsl_dpp_p)
    let gsl_dpp_ub = bytes.from_text(gsl_dpp_unit)
    let gsl_dpp_un = length of gsl_dpp_ub
    let gsl_dpp_ui = 0
    while gsl_dpp_ui < gsl_dpp_un
      let gsl_dpp_ust = utf8_char_step(gsl_dpp_ub, gsl_dpp_un, gsl_dpp_ui)
      if gsl_dpp_ust <= 0 then
        give 0
      end
      let gsl_dpp_ucp = codepoint_from_bytes(gsl_dpp_ub, gsl_dpp_ui, gsl_dpp_ust)
      if not (is_dropped_scan_codepoint(gsl_dpp_ucp, gsl_dpp_forbidden)) then
        give 0
      end
      set gsl_dpp_ui to gsl_dpp_ui + gsl_dpp_ust
    end
    let gsl_dpp_maxk = floor(gsl_dpp_lim / gsl_dpp_p)
    if gsl_dpp_maxk <= 0 then
      give 0
    end
    let gsl_dpp_full = repeat_text_chars(gsl_dpp_unit, gsl_dpp_maxk)
    let gsl_dpp_lo = 1
    let gsl_dpp_hi = gsl_dpp_maxk
    while gsl_dpp_lo < gsl_dpp_hi
      let gsl_dpp_mid = floor((gsl_dpp_lo + gsl_dpp_hi + 1) / 2)
      let gsl_dpp_len = gsl_dpp_mid * gsl_dpp_p
      if text.slice(gsl_dpp_s, gsl_dpp_pos, gsl_dpp_len) == text.slice(gsl_dpp_full, 0, gsl_dpp_len) then
        set gsl_dpp_lo to gsl_dpp_mid
      else
        set gsl_dpp_hi to gsl_dpp_mid - 1
      end
    end
    give gsl_dpp_lo * gsl_dpp_p
  end

  to same_char_suffix_len_at(gsl_scs_s, gsl_scs_start, gsl_scs_len, gsl_scs_ch)
    if not (is_text(gsl_scs_s)) then
      give 0
    end
    if not (is_text(gsl_scs_ch)) then
      give 0
    end
    if length of gsl_scs_ch != 1 then
      give 0
    end
    if gsl_scs_start < 0 or gsl_scs_len <= 0 then
      give 0
    end
    let gsl_scs_total = length of gsl_scs_s
    if gsl_scs_start >= gsl_scs_total then
      give 0
    end
    let gsl_scs_n = gsl_scs_len
    if gsl_scs_n > gsl_scs_total - gsl_scs_start then
      set gsl_scs_n to gsl_scs_total - gsl_scs_start
    end
    let gsl_scs_seg = text.slice(gsl_scs_s, gsl_scs_start, gsl_scs_n)
    if text.replace(gsl_scs_seg, gsl_scs_ch, "") == "" then
      give gsl_scs_n
    end
    let gsl_scs_lo = 0
    let gsl_scs_hi = gsl_scs_n
    while gsl_scs_lo < gsl_scs_hi
      let gsl_scs_mid = floor((gsl_scs_lo + gsl_scs_hi + 1) / 2)
      let gsl_scs_probe = text.slice(gsl_scs_seg, gsl_scs_n - gsl_scs_mid, gsl_scs_mid)
      if text.replace(gsl_scs_probe, gsl_scs_ch, "") == "" then
        set gsl_scs_lo to gsl_scs_mid
      else
        set gsl_scs_hi to gsl_scs_mid - 1
      end
    end
    give gsl_scs_lo
  end

  to stream_skip_stripped_chars(gsl_ssc_s, gsl_ssc_pos, gsl_ssc_total)
    if gsl_ssc_pos >= gsl_ssc_total then
      give {skipped_chars: 0, exceeded: no}
    end
    let gsl_ssc_first = text.slice(gsl_ssc_s, gsl_ssc_pos, 1)
    let gsl_ssc_fb = bytes.from_text(gsl_ssc_first)
    let gsl_ssc_fskip = no
    if length of gsl_ssc_fb == 1 then
      let gsl_ssc_fc = gsl_ssc_fb[0]
      if (gsl_ssc_fc < 32 and gsl_ssc_fc != 9 and gsl_ssc_fc != 10 and gsl_ssc_fc != 13) or gsl_ssc_fc == 127 then
        set gsl_ssc_fskip to yes
      end
    else
      let gsl_ssc_fcp = codepoint_from_char(gsl_ssc_first)
      if gsl_ssc_fcp != 133 and gsl_ssc_fcp != 8232 and gsl_ssc_fcp != 8233 then
        if gsl_ssc_fcp == 144 or gsl_ssc_fcp == 152 or gsl_ssc_fcp == 155 or gsl_ssc_fcp == 157 or gsl_ssc_fcp == 158 or gsl_ssc_fcp == 159 then
          set gsl_ssc_fskip to yes
        else
          if is_forbidden_codepoint(gsl_ssc_fcp) then
            set gsl_ssc_fskip to yes
          end
        end
      end
    end
    if not gsl_ssc_fskip then
      give {skipped_chars: 0, exceeded: no}
    end
    let gsl_ssc_ascii_cap = max_sanitize_scan_chars_value()
    let gsl_ssc_unicode_cap = 49152
    // Fast-path long homogeneous forbidden runs without stepping per
    // codepoint; mixed sequences still use the bounded scanner below.
    let gsl_ssc_first_bytes = length of gsl_ssc_fb
    let gsl_ssc_fb0 = 0
    if gsl_ssc_first_bytes == 1 then
      set gsl_ssc_fb0 to gsl_ssc_fb[0]
    end
    let gsl_ssc_escape_head = gsl_ssc_fb0 == 27 or gsl_ssc_fb0 == 144 or gsl_ssc_fb0 == 152 or gsl_ssc_fb0 == 155 or gsl_ssc_fb0 == 157 or gsl_ssc_fb0 == 158 or gsl_ssc_fb0 == 159 or gsl_ssc_fb0 == 133
    if not gsl_ssc_escape_head then
      let gsl_ssc_rem = gsl_ssc_total - gsl_ssc_pos
      let gsl_ssc_run_cap = gsl_ssc_ascii_cap
      if gsl_ssc_first_bytes != 1 then
        set gsl_ssc_run_cap to gsl_ssc_unicode_cap
      end
      if gsl_ssc_run_cap > gsl_ssc_rem then
        set gsl_ssc_run_cap to gsl_ssc_rem
      end
      if gsl_ssc_run_cap > 63 then
        let gsl_ssc_run = same_char_prefix_len_at(gsl_ssc_s, gsl_ssc_pos, gsl_ssc_first, gsl_ssc_run_cap)
        if gsl_ssc_run > 63 then
          let gsl_ssc_ex = no
          if gsl_ssc_run >= gsl_ssc_run_cap and gsl_ssc_rem > gsl_ssc_run_cap then
            set gsl_ssc_ex to yes
          end
          give {skipped_chars: gsl_ssc_run, exceeded: gsl_ssc_ex}
        end
      end
    end
    let gsl_ssc_escape_cap = max_sanitize_chars_value() * 2
    let gsl_ssc_window_cap = max_sanitize_stream_chars_value()
    let gsl_ssc_unicode_used = 0
    let gsl_ssc_chars_total = 0
    let gsl_ssc_exceeded = no
    let gsl_ssc_stop = no
    let gsl_ssc_cur = gsl_ssc_pos
    while gsl_ssc_cur < gsl_ssc_total and not gsl_ssc_stop and not gsl_ssc_exceeded
      let gsl_ssc_rem = gsl_ssc_total - gsl_ssc_cur
      let gsl_ssc_win_chars = gsl_ssc_window_cap
      if gsl_ssc_win_chars > gsl_ssc_rem then
        set gsl_ssc_win_chars to gsl_ssc_rem
      end
      // Leave bounded look-ahead for an escape sequence crossing the window
      // edge without ever materializing the unbounded remainder.
      let gsl_ssc_probe_chars = gsl_ssc_win_chars
      if gsl_ssc_cur + gsl_ssc_probe_chars < gsl_ssc_total then
        let gsl_ssc_ext = gsl_ssc_escape_cap
        let gsl_ssc_left = gsl_ssc_total - (gsl_ssc_cur + gsl_ssc_probe_chars)
        if gsl_ssc_ext > gsl_ssc_left then
          set gsl_ssc_ext to gsl_ssc_left
        end
        set gsl_ssc_probe_chars to gsl_ssc_probe_chars + gsl_ssc_ext
      end
      let gsl_ssc_win = text.slice(gsl_ssc_s, gsl_ssc_cur, gsl_ssc_probe_chars)
      let gsl_ssc_b = bytes.from_text(gsl_ssc_win)
      let gsl_ssc_bn = length of gsl_ssc_b
      let gsl_ssc_i = 0
      let gsl_ssc_consumed = 0
      let gsl_ssc_win_stop = no
      while gsl_ssc_i < gsl_ssc_bn and not gsl_ssc_win_stop and not gsl_ssc_exceeded
        if gsl_ssc_chars_total >= gsl_ssc_ascii_cap or gsl_ssc_unicode_used >= gsl_ssc_unicode_cap then
          set gsl_ssc_exceeded to yes
        else
          let gsl_ssc_b0 = gsl_ssc_b[gsl_ssc_i]
          if gsl_ssc_b0 < 128 then
            if gsl_ssc_b0 == 27 then
              let gsl_ssc_esc = ascii_escape_skip_bytes(gsl_ssc_b, gsl_ssc_bn, gsl_ssc_i)
              if gsl_ssc_esc.ascii and gsl_ssc_esc.complete and gsl_ssc_esc.stop > gsl_ssc_i and (gsl_ssc_esc.stop - gsl_ssc_i) <= gsl_ssc_escape_cap then
                let gsl_ssc_add = gsl_ssc_esc.stop - gsl_ssc_i
                if gsl_ssc_chars_total + gsl_ssc_add > gsl_ssc_ascii_cap then
                  set gsl_ssc_exceeded to yes
                else
                  set gsl_ssc_chars_total to gsl_ssc_chars_total + gsl_ssc_add
                  set gsl_ssc_consumed to gsl_ssc_consumed + gsl_ssc_add
                  set gsl_ssc_i to gsl_ssc_esc.stop
                end
              else
                set gsl_ssc_win_stop to yes
              end
            else
              if (gsl_ssc_b0 < 32 and gsl_ssc_b0 != 9 and gsl_ssc_b0 != 10 and gsl_ssc_b0 != 13) or gsl_ssc_b0 == 127 then
                if gsl_ssc_chars_total + 1 > gsl_ssc_ascii_cap then
                  set gsl_ssc_exceeded to yes
                else
                  set gsl_ssc_i to gsl_ssc_i + 1
                  set gsl_ssc_chars_total to gsl_ssc_chars_total + 1
                  set gsl_ssc_consumed to gsl_ssc_consumed + 1
                end
              else
                set gsl_ssc_win_stop to yes
              end
            end
          else
            let gsl_ssc_st = utf8_char_step(gsl_ssc_b, gsl_ssc_bn, gsl_ssc_i)
            if gsl_ssc_st <= 0 then
              set gsl_ssc_win_stop to yes
            else
              let gsl_ssc_cp = codepoint_from_bytes(gsl_ssc_b, gsl_ssc_i, gsl_ssc_st)
              if gsl_ssc_cp == 144 or gsl_ssc_cp == 152 or gsl_ssc_cp == 155 or gsl_ssc_cp == 157 or gsl_ssc_cp == 158 or gsl_ssc_cp == 159 then
                let gsl_ssc_c1 = skip_c1_escape_bytes(gsl_ssc_b, gsl_ssc_bn, gsl_ssc_i, gsl_ssc_cp, gsl_ssc_st)
                if gsl_ssc_c1.chars > gsl_ssc_escape_cap or gsl_ssc_chars_total + gsl_ssc_c1.chars > gsl_ssc_ascii_cap then
                  if gsl_ssc_c1.chars > gsl_ssc_escape_cap then
                    set gsl_ssc_win_stop to yes
                  else
                    set gsl_ssc_exceeded to yes
                  end
                else
                  set gsl_ssc_chars_total to gsl_ssc_chars_total + gsl_ssc_c1.chars
                  set gsl_ssc_consumed to gsl_ssc_consumed + gsl_ssc_c1.chars
                  set gsl_ssc_unicode_used to gsl_ssc_unicode_used + 1
                  set gsl_ssc_i to gsl_ssc_c1.stop
                end
              else
                if gsl_ssc_cp != 133 and gsl_ssc_cp != 8232 and gsl_ssc_cp != 8233 and is_forbidden_codepoint(gsl_ssc_cp) then
                  if gsl_ssc_chars_total + 1 > gsl_ssc_ascii_cap or gsl_ssc_unicode_used + 1 > gsl_ssc_unicode_cap then
                    set gsl_ssc_exceeded to yes
                  else
                    set gsl_ssc_i to gsl_ssc_i + gsl_ssc_st
                    set gsl_ssc_chars_total to gsl_ssc_chars_total + 1
                    set gsl_ssc_consumed to gsl_ssc_consumed + 1
                    set gsl_ssc_unicode_used to gsl_ssc_unicode_used + 1
                  end
                else
                  set gsl_ssc_win_stop to yes
                end
              end
            end
          end
        end
      end
      if gsl_ssc_exceeded then
        set gsl_ssc_stop to yes
      else
        if gsl_ssc_win_stop then
          set gsl_ssc_stop to yes
        else
          if gsl_ssc_consumed <= 0 then
            set gsl_ssc_stop to yes
          else
            set gsl_ssc_cur to gsl_ssc_cur + gsl_ssc_consumed
          end
        end
      end
    end
    give {skipped_chars: gsl_ssc_chars_total, exceeded: gsl_ssc_exceeded}
  end

  to sanitize_limited(gsl_72w_value, gsl_72w_limit)
    let gsl_72w_lim = clamp_whole(gsl_72w_limit, 0, 0, max_label_chars_value())
    if gsl_72w_lim <= 0 then
      give ""
    end
    if not (is_text(gsl_72w_value)) then
      give sanitize_limited_once(gsl_72w_value, gsl_72w_lim, no)
    end
    let gsl_72w_total = bounded_text_length(gsl_72w_value, max_sanitize_ingress_chars_value())
    if gsl_72w_total > max_sanitize_ingress_chars_value() then
      give ""
    end
    let gsl_72w_work = gsl_72w_value
    // Homogeneous long runs (e.g. multi-megabyte forbidden controls or mark
    // bombs) can be classified in one native replace operation before any
    // per-codepoint scan budget is spent.
    if gsl_72w_total > 256 then
      let gsl_72w_first = text.slice(gsl_72w_work, 0, 1)
      if length of gsl_72w_first > 0 then
        if text.replace(gsl_72w_work, gsl_72w_first, "") == "" then
          let gsl_72w_fcp = codepoint_from_char(gsl_72w_first)
          if gsl_72w_fcp == 9 or gsl_72w_fcp == 10 or gsl_72w_fcp == 13 or gsl_72w_fcp == 133 or gsl_72w_fcp == 8232 or gsl_72w_fcp == 8233 then
            let gsl_72w_spaces = gsl_72w_total
            if gsl_72w_spaces > gsl_72w_lim then
              set gsl_72w_spaces to gsl_72w_lim
            end
            give spaces_with_limit(gsl_72w_spaces, gsl_72w_lim)
          end
          if is_forbidden_codepoint(gsl_72w_fcp) then
            give ""
          end
          if gsl_72w_fcp == 8205 or is_cluster_mark_codepoint(gsl_72w_fcp) then
            give ""
          end
        end
      end
    end
    // Fast-path a single printable base followed by one repeated non-base
    // codepoint (combining-mark bombs and control floods) in native string
    // operations instead of scanning every repeated codepoint.
    if gsl_72w_total > 256 then
      let gsl_72w_head = text.slice(gsl_72w_work, 0, 1)
      if length of gsl_72w_head > 0 and is_printable_ascii_text(gsl_72w_head) then
        let gsl_72w_rest = text.slice(gsl_72w_work, 1, gsl_72w_total - 1)
        let gsl_72w_rc = text.slice(gsl_72w_rest, 0, 1)
        if length of gsl_72w_rc > 0 then
          if text.replace(gsl_72w_rest, gsl_72w_rc, "") == "" then
            let gsl_72w_rcp = codepoint_from_char(gsl_72w_rc)
            if gsl_72w_rcp == 9 or gsl_72w_rcp == 10 or gsl_72w_rcp == 13 or gsl_72w_rcp == 133 or gsl_72w_rcp == 8232 or gsl_72w_rcp == 8233 then
              let gsl_72w_gl = gsl_72w_total - 1
              if gsl_72w_gl > gsl_72w_lim - 1 then
                set gsl_72w_gl to gsl_72w_lim - 1
              end
              if gsl_72w_gl < 0 then
                set gsl_72w_gl to 0
              end
              give trim_text_chars(gsl_72w_head + spaces_with_limit(gsl_72w_gl, gsl_72w_lim), gsl_72w_lim)
            end
            if is_forbidden_codepoint(gsl_72w_rcp) then
              give trim_text_chars(gsl_72w_head, gsl_72w_lim)
            end
            if gsl_72w_rcp == 8205 then
              // A ZWJ run with no valid emoji/script neighbors is stripped,
              // including the trailing joiners, exactly like the slow path.
              give trim_text_chars(gsl_72w_head, gsl_72w_lim)
            end
            if is_cluster_mark_codepoint(gsl_72w_rcp) then
              let gsl_72w_keep = max_combining_marks_value()
              let gsl_72w_rcount = gsl_72w_total - 1
              if gsl_72w_keep > gsl_72w_rcount then
                set gsl_72w_keep to gsl_72w_rcount
              end
              give trim_text_chars(gsl_72w_head + text.slice(gsl_72w_rest, 0, gsl_72w_keep), gsl_72w_lim)
            end
            // Hangul Jamo runs form bounded clusters, so only plain non-join
            // repeated codepoints take the direct slice path.
            if not (gsl_72w_rcp >= 4352 and gsl_72w_rcp <= 4607) and not (gsl_72w_rcp >= 43360 and gsl_72w_rcp <= 43391) and not (gsl_72w_rcp >= 55216 and gsl_72w_rcp <= 55295) then
              let gsl_72w_take = gsl_72w_total
              if gsl_72w_take > gsl_72w_lim then
                set gsl_72w_take to gsl_72w_lim
              end
              give text.slice(gsl_72w_work, 0, gsl_72w_take)
            end
          end
        end
      end
    end
    // Fast-skip leading C0 controls (other than whitespace) and DEL. These are
    // always stripped, so a huge control prefix needs no per-codepoint scan.
    if gsl_72w_total > 0 then
      let gsl_72w_fb = bytes.from_text(text.slice(gsl_72w_work, 0, 1))
      let gsl_72w_first_drop = no
      if length of gsl_72w_fb == 1 then
        let gsl_72w_fc = gsl_72w_fb[0]
        set gsl_72w_first_drop to gsl_72w_fc < 32 and gsl_72w_fc != 9 and gsl_72w_fc != 10 and gsl_72w_fc != 13 and gsl_72w_fc != 27
        if gsl_72w_fc == 127 then
          set gsl_72w_first_drop to yes
        end
      end
      if gsl_72w_first_drop then
        let gsl_72w_skip = 0
        let gsl_72w_skip_budget = max_sanitize_scan_chars_value()
        let gsl_72w_skip_chunk = max_sanitize_stream_chars_value()
        let gsl_72w_skip_stop = no
        if gsl_72w_total > 256 then
          let gsl_72w_run_cap = gsl_72w_total
          if gsl_72w_run_cap > gsl_72w_skip_budget then
            set gsl_72w_run_cap to gsl_72w_skip_budget
          end
          let gsl_72w_run = same_char_prefix_len(gsl_72w_work, text.slice(gsl_72w_work, 0, 1), gsl_72w_run_cap)
          if gsl_72w_run > gsl_72w_skip then
            set gsl_72w_skip to gsl_72w_run
          end
        end
        while gsl_72w_skip < gsl_72w_total and gsl_72w_skip < gsl_72w_skip_budget and not gsl_72w_skip_stop
          let gsl_72w_win_len = gsl_72w_total - gsl_72w_skip
          if gsl_72w_win_len > gsl_72w_skip_chunk then
            set gsl_72w_win_len to gsl_72w_skip_chunk
          end
          let gsl_72w_win_bytes = bytes.from_text(text.slice(gsl_72w_work, gsl_72w_skip, gsl_72w_win_len))
          let gsl_72w_wi = 0
          let gsl_72w_wn = length of gsl_72w_win_bytes
          while gsl_72w_wi < gsl_72w_wn and gsl_72w_skip < gsl_72w_skip_budget
            let gsl_72w_b = gsl_72w_win_bytes[gsl_72w_wi]
            let gsl_72w_drop = gsl_72w_b < 32 and gsl_72w_b != 9 and gsl_72w_b != 10 and gsl_72w_b != 13 and gsl_72w_b != 27
            if gsl_72w_b == 127 then
              set gsl_72w_drop to yes
            end
            if not gsl_72w_drop then
              set gsl_72w_skip_stop to yes
              break
            end
            set gsl_72w_skip to gsl_72w_skip + 1
            set gsl_72w_wi to gsl_72w_wi + 1
          end
          if gsl_72w_wi < gsl_72w_wn then
            set gsl_72w_skip_stop to yes
          end
        end
        if gsl_72w_skip > 0 then
          if gsl_72w_skip >= gsl_72w_total then
            give ""
          end
          // Skipping a bounded prefix does not discard the suffix: continue
          // streaming from the remaining text within the content-scan budget.
          set gsl_72w_work to text.slice(gsl_72w_work, gsl_72w_skip, gsl_72w_total - gsl_72w_skip)
          set gsl_72w_total to gsl_72w_total - gsl_72w_skip
        end
      end
    end
    // Streaming chunk size bounds per-chunk scanning independently of the
    // output budget. Tiny output budgets must not force thousands of chunks
    // over a long mark/control-heavy label.
    let gsl_72w_chunk = max_sanitize_chars_value()
    if gsl_72w_total <= gsl_72w_chunk then
      give sanitize_limited_once(gsl_72w_work, gsl_72w_lim, no)
    end
    // If the full input fits within the output budget, sanitize it in one pass
    // so grapheme clusters are never split across chunk boundaries.
    if gsl_72w_total <= gsl_72w_lim then
      give sanitize_limited_once(gsl_72w_work, gsl_72w_lim, no)
    end
    // Stream long text in bounded chunks until the output budget is met or the
    // input is exhausted. This prevents a huge stripped-control prefix from
    // silently discarding visible text beyond a fixed scan prefix.
    let gsl_72w_out = ""
    let gsl_72w_pos = 0
    // Budget the full label-sized scan window (the maximum caller output
    // limit) so long combining-mark/control mixes never hide later visible
    // text. Control/escape prefixes skipped below do not consume this budget.
    let gsl_72w_scan_budget = max_label_chars_value()
    let gsl_72w_scan_used = 0
    // Stripped prefixes are skipped with their own budget so they never
    // consume the content-scan budget needed to reach a visible suffix. The
    // skip bound tracks the remaining input length instead of a fixed cap, so
    // a stripped prefix longer than the historical ~1.31M combined caps still
    // cannot erase trailing visible text.
    let gsl_72w_skip_total = 0
    let gsl_72w_skip_cap = gsl_72w_total
    while gsl_72w_pos < gsl_72w_total and gsl_72w_scan_used < gsl_72w_scan_budget and length of gsl_72w_out < gsl_72w_lim
      // Skip always-dropped prefixes with their own drop-skip budget (bounded
      // by ingress length) so stripped codepoints never consume the content
      // scan budget. Leading unattached marks/ZWJ/selectors are only skipped
      // while no base is emitted; simple forbidden controls and redundant ZWJ
      // runs are skipped anywhere.
      if gsl_72w_skip_total < gsl_72w_skip_cap then
        let gsl_72w_skip_more = yes
        while gsl_72w_skip_more and gsl_72w_pos < gsl_72w_total and gsl_72w_skip_total < gsl_72w_skip_cap
          set gsl_72w_skip_more to no
          if length of gsl_72w_out == 0 then
            let gsl_72w_lead = stream_skip_leading_dropped_chars(gsl_72w_work, gsl_72w_pos, gsl_72w_total)
            if gsl_72w_lead > 0 then
              set gsl_72w_pos to gsl_72w_pos + gsl_72w_lead
              set gsl_72w_skip_total to gsl_72w_skip_total + gsl_72w_lead
              set gsl_72w_skip_more to yes
            end
          end
          if gsl_72w_pos < gsl_72w_total then
            let gsl_72w_skip = stream_skip_stripped_chars(gsl_72w_work, gsl_72w_pos, gsl_72w_total)
            if gsl_72w_skip.skipped_chars > 0 then
              set gsl_72w_pos to gsl_72w_pos + gsl_72w_skip.skipped_chars
              set gsl_72w_skip_total to gsl_72w_skip_total + gsl_72w_skip.skipped_chars
              set gsl_72w_skip_more to yes
            end
          end
          if gsl_72w_pos < gsl_72w_total then
            let gsl_72w_zwj = stream_skip_redundant_zwj_chars(gsl_72w_work, gsl_72w_pos, gsl_72w_total)
            if gsl_72w_zwj > 0 then
              set gsl_72w_pos to gsl_72w_pos + gsl_72w_zwj
              set gsl_72w_skip_total to gsl_72w_skip_total + gsl_72w_zwj
              set gsl_72w_skip_more to yes
            end
          end
        end
      end
      if gsl_72w_pos >= gsl_72w_total then
        break
      end
      if length of gsl_72w_out >= gsl_72w_lim then
        break
      end
      let gsl_72w_budget_left = gsl_72w_scan_budget - gsl_72w_scan_used
      if gsl_72w_budget_left <= 0 then
        break
      end
      let gsl_72w_take = gsl_72w_total - gsl_72w_pos
      if gsl_72w_take > gsl_72w_chunk then
        set gsl_72w_take to gsl_72w_chunk
      end
      if gsl_72w_take > gsl_72w_budget_left then
        set gsl_72w_take to gsl_72w_budget_left
      end
      if gsl_72w_take <= 0 then
        break
      end
      let gsl_72w_plan = safe_chunk_take(gsl_72w_work, gsl_72w_pos, gsl_72w_take, gsl_72w_total)
      if gsl_72w_plan.drop_rest then
        break
      end
      set gsl_72w_take to gsl_72w_plan.take
      if gsl_72w_take <= 0 then
        break
      end
      let gsl_72w_state = tail_cluster_state(gsl_72w_out)
      let gsl_72w_piece = text.slice(gsl_72w_work, gsl_72w_pos, gsl_72w_take)
      let gsl_72w_allow = max_combining_marks_value() - gsl_72w_state.mark_run
      if gsl_72w_allow < 0 then
        set gsl_72w_allow to 0
      end
      set gsl_72w_piece to trim_stream_leading_marks(gsl_72w_piece, gsl_72w_allow)
      let gsl_72w_attached = no
      if length of gsl_72w_out > 0 then
        set gsl_72w_attached to yes
      end
      let gsl_72w_clean = sanitize_limited_once_carry(gsl_72w_piece, gsl_72w_lim, gsl_72w_attached, gsl_72w_state, yes)
      let gsl_72w_clean_len = length of gsl_72w_clean
      let gsl_72w_cut = no
      if length of gsl_72w_clean > 0 then
        let gsl_72w_room = gsl_72w_lim - length of gsl_72w_out
        if gsl_72w_clean_len > gsl_72w_room then
          set gsl_72w_cut to yes
          set gsl_72w_clean to trim_text_chars(gsl_72w_clean, gsl_72w_room)
        end
        if length of gsl_72w_clean > 0 then
          set gsl_72w_out to gsl_72w_out + gsl_72w_clean
        end
      end
      set gsl_72w_pos to gsl_72w_pos + gsl_72w_take
      // Entirely-dropped chunks are accounted on the separate drop-skip path
      // and must not exhaust the content-scan budget needed for a suffix.
      if gsl_72w_clean_len > 0 then
        set gsl_72w_scan_used to gsl_72w_scan_used + gsl_72w_take
      end
      if not gsl_72w_cut and length of gsl_72w_out < gsl_72w_lim and gsl_72w_pos < gsl_72w_total then
        // The chunk sanitizer may have stopped before its limit because the
        // next grapheme cluster did not fit. A later chunk must not resume
        // after that skipped cluster: probe one extra cluster window to tell
        // "chunk exhausted" apart from "cluster overflow cut the output".
        // Only possible when the remaining output room is within one maximum
        // cluster width, so ordinary control-heavy chunks avoid the probe.
        if gsl_72w_lim - gsl_72w_clean_len <= max_grapheme_cluster_codepoints_value() then
          let gsl_72w_probe_lim = gsl_72w_lim + max_grapheme_cluster_codepoints_value()
          let gsl_72w_probe = sanitize_limited_once_carry(gsl_72w_piece, gsl_72w_probe_lim, gsl_72w_attached, gsl_72w_state, yes)
          if length of gsl_72w_probe > gsl_72w_clean_len then
            set gsl_72w_cut to yes
          end
        end
      end
      if gsl_72w_cut then
        break
      end
    end
    give gsl_72w_out
  end

  to sanitize_line(gsl_72_in)
    give sanitize_limited(gsl_72_in, max_sanitize_chars_value())
  end

  to clean_utf8_bytes(gsl_70c_b)
    give clean_utf8_bytes_limited(gsl_70c_b, max_sanitize_chars_value())
  end

  to safe_text(value)
    give sanitize_limited(value, max_sanitize_chars_value())
  end

  to spaces_with_limit(gsl_43_in, gsl_43_cap)
    let gsl_43_capl = clamp_whole(gsl_43_cap, 0, 0, max_label_chars_value())
    let gsl_43_n = clamp_whole(gsl_43_in, 0, 0, gsl_43_capl)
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

  to spaces(gsl_43_in)
    give spaces_with_limit(gsl_43_in, max_text_width_value())
  end

  to is_zero_width_codepoint(gsl_73z_cp)
    if not (is_finite_number(gsl_73z_cp)) then
      give no
    end
    if gsl_73z_cp != floor(gsl_73z_cp) then
      give no
    end
    if gsl_73z_cp < 0 or gsl_73z_cp > 1114111 then
      give no
    end
    if gsl_73z_cp >= 32 and gsl_73z_cp <= 126 then
      give no
    end
    // Combining diacritical marks (U+0300..U+036F, including U+034F CGJ)
    // are zero-width; short-circuit before the full UCD range tree.
    if gsl_73z_cp >= 768 and gsl_73z_cp <= 879 then
      give yes
    end
    // All Unicode noncharacters and Default_Ignorable code points are
    // zero-width/invisible for layout and must be treated as such even when
    // they appear in the supplementary/default-ignorable gaps.
    if is_noncharacter_codepoint(gsl_73z_cp) then
      give yes
    end
    if is_denied_default_ignorable_codepoint(gsl_73z_cp) then
      give yes
    end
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
    if not (is_finite_number(gsl_73w_cp)) then
      give no
    end
    if gsl_73w_cp != floor(gsl_73w_cp) then
      give no
    end
    if gsl_73w_cp < 0 or gsl_73w_cp > 1114111 then
      give no
    end
    // No wide codepoints occur below the Hangul Jamo block (U+1100).
    if gsl_73w_cp < 4352 then
      give no
    end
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
    if not (is_finite_number(gsl_73_cp)) then
      give 0
    end
    if gsl_73_cp != floor(gsl_73_cp) then
      give 0
    end
    if gsl_73_cp < 0 or gsl_73_cp > 1114111 then
      give 0
    end
    if gsl_73_cp >= 32 and gsl_73_cp <= 126 then
      give 1
    end
    if gsl_73_cp >= 768 and gsl_73_cp <= 879 then
      give 0
    end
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
    if not (is_text(gsl_74_cluster)) then
      give 0
    end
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
    while gsl_74_pos < gsl_74_n
      // Inline strict UTF-8 decode with the same validation rules as
      // utf8_char_step / codepoint_from_bytes, avoiding two validator calls
      // per codepoint on dense combining clusters.
      let gsl_74_b0 = gsl_74_buf[gsl_74_pos]
      let gsl_74_step = 0
      let gsl_74_cp = -1
      if gsl_74_b0 >= 32 and gsl_74_b0 <= 126 then
        set gsl_74_step to 1
        set gsl_74_cp to gsl_74_b0
      else
        if gsl_74_b0 >= 194 and gsl_74_b0 <= 223 then
          if gsl_74_pos + 1 < gsl_74_n then
            let gsl_74_c1 = gsl_74_buf[gsl_74_pos + 1]
            if gsl_74_c1 >= 128 and gsl_74_c1 <= 191 then
              set gsl_74_step to 2
              set gsl_74_cp to (gsl_74_b0 - 192) * 64 + (gsl_74_c1 - 128)
            end
          end
        else
          if gsl_74_b0 >= 224 and gsl_74_b0 <= 239 then
            if gsl_74_pos + 2 < gsl_74_n then
              let gsl_74_c1 = gsl_74_buf[gsl_74_pos + 1]
              let gsl_74_c2 = gsl_74_buf[gsl_74_pos + 2]
              if gsl_74_c1 >= 128 and gsl_74_c1 <= 191 and gsl_74_c2 >= 128 and gsl_74_c2 <= 191 then
                if not ((gsl_74_b0 == 224 and gsl_74_c1 < 160) or (gsl_74_b0 == 237 and gsl_74_c1 > 159)) then
                  set gsl_74_step to 3
                  set gsl_74_cp to (gsl_74_b0 - 224) * 4096 + (gsl_74_c1 - 128) * 64 + (gsl_74_c2 - 128)
                end
              end
            end
          else
            if gsl_74_b0 >= 240 and gsl_74_b0 <= 244 then
              if gsl_74_pos + 3 < gsl_74_n then
                let gsl_74_c1 = gsl_74_buf[gsl_74_pos + 1]
                let gsl_74_c2 = gsl_74_buf[gsl_74_pos + 2]
                let gsl_74_c3 = gsl_74_buf[gsl_74_pos + 3]
                if gsl_74_c1 >= 128 and gsl_74_c1 <= 191 and gsl_74_c2 >= 128 and gsl_74_c2 <= 191 and gsl_74_c3 >= 128 and gsl_74_c3 <= 191 then
                  if not ((gsl_74_b0 == 240 and gsl_74_c1 < 144) or (gsl_74_b0 == 244 and gsl_74_c1 > 143)) then
                    set gsl_74_step to 4
                    set gsl_74_cp to (gsl_74_b0 - 240) * 262144 + (gsl_74_c1 - 128) * 4096 + (gsl_74_c2 - 128) * 64 + (gsl_74_c3 - 128)
                  end
                end
              end
            end
          end
        end
      end
      if gsl_74_step <= 0 then
        set gsl_74_pos to gsl_74_pos + 1
      else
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
        if gsl_74_seen > max_grapheme_cluster_codepoints_value() then
          // Reject oversized clusters instead of returning a prefix-derived
          // width from only the first 64 codepoints.
          give 0
        end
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

  to cell_width_ascii_marks_fast(gsl_am_text, gsl_am_len)
    // Single-pass fast path for labels made only of printable ASCII and
    // U+0300..U+036F combining diacritics. Every ASCII base is a one-cell
    // cluster and marks collapse to zero width; clusters exceeding the maximum
    // grapheme length contribute zero exactly like cluster_cell_width rejects
    // them. Returns {ok: no} on any other scalar so the grapheme path handles
    // emoji, ZWJ, wide scripts, and controls unchanged.
    let gsl_am_view = text.slice(gsl_am_text, 0, gsl_am_len)
    let gsl_am_buf = bytes.from_text(gsl_am_view)
    let gsl_am_n = length of gsl_am_buf
    let gsl_am_pos = 0
    let gsl_am_total = 0
    let gsl_am_cluster_count = 0
    let gsl_am_cluster_width = 0
    while gsl_am_pos < gsl_am_n
      let gsl_am_b0 = gsl_am_buf[gsl_am_pos]
      if gsl_am_b0 >= 32 and gsl_am_b0 <= 126 then
        if gsl_am_cluster_count <= max_grapheme_cluster_codepoints_value() then
          set gsl_am_total to gsl_am_total + gsl_am_cluster_width
        end
        set gsl_am_cluster_count to 1
        set gsl_am_cluster_width to 1
        set gsl_am_pos to gsl_am_pos + 1
      else
        if gsl_am_b0 >= 204 and gsl_am_b0 <= 205 then
          if gsl_am_pos + 1 >= gsl_am_n then
            give {ok: no, width: 0}
          end
          let gsl_am_b1 = gsl_am_buf[gsl_am_pos + 1]
          if gsl_am_b1 < 128 or gsl_am_b1 > 191 then
            give {ok: no, width: 0}
          end
          let gsl_am_cp = (gsl_am_b0 - 192) * 64 + (gsl_am_b1 - 128)
          if gsl_am_cp < 768 or gsl_am_cp > 879 then
            give {ok: no, width: 0}
          end
          set gsl_am_cluster_count to gsl_am_cluster_count + 1
          set gsl_am_pos to gsl_am_pos + 2
        else
          give {ok: no, width: 0}
        end
      end
    end
    if gsl_am_cluster_count <= max_grapheme_cluster_codepoints_value() then
      set gsl_am_total to gsl_am_total + gsl_am_cluster_width
    end
    give {ok: yes, width: gsl_am_total}
  end

  to cell_width_of_clean_text(gsl_75_clean)
    if not (is_text(gsl_75_clean)) then
      give 0
    end
    if is_printable_ascii_text(gsl_75_clean) then
      give length of gsl_75_clean
    end
    // Bound the input before materializing graphemes; reject oversized direct
    // caller inputs instead of allocating an unbounded cluster list.
    let gsl_75_cap = max_label_chars_value()
    let gsl_75_len = bounded_text_length(gsl_75_clean, gsl_75_cap)
    if gsl_75_len > gsl_75_cap then
      give 0
    end
    let gsl_75_fast = cell_width_ascii_marks_fast(gsl_75_clean, gsl_75_len)
    if gsl_75_fast.ok then
      give gsl_75_fast.width
    end
    let gsl_75_view = text.slice(gsl_75_clean, 0, gsl_75_len)
    let gsl_75_clusters = text.graphemes(gsl_75_view)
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

  to text_width(gsl_64_in)
    give cell_width_of_clean_text(sanitize_line(gsl_64_in))
  end

  to plain_safe_width_codepoint(gsl_76p_cp)
    if not (is_finite_number(gsl_76p_cp)) then
      give 0
    end
    if gsl_76p_cp != floor(gsl_76p_cp) then
      give 0
    end
    if gsl_76p_cp < 0 or gsl_76p_cp > 1114111 then
      give 0
    end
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
    if not (is_text(gsl_76p_clean)) then
      give {ok: no, text: "", width: 0}
    end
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
    if not (is_text(gsl_76p_clean)) then
      give {ok: no, text: "", width: 0}
    end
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
      let gsl_76p_step = utf8_char_step(gsl_76p_buf, gsl_76p_n, gsl_76p_pos)
      if gsl_76p_step == 0 then
        give {ok: no, text: "", width: 0}
      end
      let gsl_76p_cp = codepoint_from_bytes(gsl_76p_buf, gsl_76p_pos, gsl_76p_step)
      let gsl_76p_cw = 0
      if gsl_76p_cp >= 32 and gsl_76p_cp <= 126 then
        set gsl_76p_cw to 1
      else
        if gsl_76p_cp >= 192 and gsl_76p_cp <= 383 and gsl_76p_cp != 173 then
          set gsl_76p_cw to 1
        else
          if (gsl_76p_cp >= 1024 and gsl_76p_cp < 1155) or (gsl_76p_cp > 1161 and gsl_76p_cp <= 1279) then
            set gsl_76p_cw to 1
          else
            if gsl_76p_cp >= 12353 and gsl_76p_cp <= 12438 then
              set gsl_76p_cw to 2
            else
              if gsl_76p_cp >= 12449 and gsl_76p_cp <= 12538 then
                set gsl_76p_cw to 2
              else
              if gsl_76p_cp >= 19968 and gsl_76p_cp <= 40959 then
                set gsl_76p_cw to 2
              else
                if gsl_76p_cp >= 44032 and gsl_76p_cp <= 55203 then
                  set gsl_76p_cw to 2
                else
                  if gsl_76p_cp >= 65281 and gsl_76p_cp <= 65374 then
                    set gsl_76p_cw to 2
                  end
                end
                end
              end
            end
          end
        end
      end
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

  to truncate_ascii_marks_parts(gsl_76am_clean, gsl_76am_w)
    // Fast path for already-clean ASCII + U+0300..U+036F combining mark rows.
    // Preserves cluster attachment at the width boundary and falls back when
    // the text contains any other scalar or an over-cap cluster.
    if not (is_text(gsl_76am_clean)) then
      give {ok: no, text: "", width: 0}
    end
    if gsl_76am_w <= 0 then
      give {ok: no, text: "", width: 0}
    end
    let gsl_76am_cap = max_label_chars_value()
    let gsl_76am_len = bounded_text_length(gsl_76am_clean, gsl_76am_cap)
    if gsl_76am_len > gsl_76am_cap then
      give {ok: no, text: "", width: 0}
    end
    if gsl_76am_len <= 0 then
      give {ok: yes, text: "", width: 0}
    end
    let gsl_76am_view = text.slice(gsl_76am_clean, 0, gsl_76am_len)
    let gsl_76am_buf = bytes.from_text(gsl_76am_view)
    let gsl_76am_n = length of gsl_76am_buf
    if gsl_76am_buf[0] < 32 or gsl_76am_buf[0] > 126 then
      give {ok: no, text: "", width: 0}
    end
    let gsl_76am_pos = 0
    let gsl_76am_chars = 0
    let gsl_76am_kept = 0
    let gsl_76am_used = 0
    while gsl_76am_pos < gsl_76am_n
      let gsl_76am_b0 = gsl_76am_buf[gsl_76am_pos]
      if gsl_76am_b0 < 32 or gsl_76am_b0 > 126 then
        give {ok: no, text: "", width: 0}
      end
      let gsl_76am_next = gsl_76am_pos + 1
      let gsl_76am_clen = 1
      let gsl_76am_cluster_valid = yes
      while gsl_76am_next < gsl_76am_n
        let gsl_76am_b1 = gsl_76am_buf[gsl_76am_next]
        if gsl_76am_b1 >= 32 and gsl_76am_b1 <= 126 then
          break
        end
        if gsl_76am_b1 >= 204 and gsl_76am_b1 <= 205 and gsl_76am_next + 1 < gsl_76am_n then
          let gsl_76am_b2 = gsl_76am_buf[gsl_76am_next + 1]
          if gsl_76am_b2 < 128 or gsl_76am_b2 > 191 then
            give {ok: no, text: "", width: 0}
          end
          let gsl_76am_cp = (gsl_76am_b1 - 192) * 64 + (gsl_76am_b2 - 128)
          if gsl_76am_cp < 768 or gsl_76am_cp > 879 then
            give {ok: no, text: "", width: 0}
          end
          set gsl_76am_clen to gsl_76am_clen + 1
          set gsl_76am_next to gsl_76am_next + 2
        else
          give {ok: no, text: "", width: 0}
        end
      end
      if gsl_76am_clen > max_grapheme_cluster_codepoints_value() then
        give {ok: no, text: "", width: 0}
      end
      set gsl_76am_chars to gsl_76am_chars + gsl_76am_clen
      if gsl_76am_used + 1 <= gsl_76am_w then
        set gsl_76am_used to gsl_76am_used + 1
        set gsl_76am_kept to gsl_76am_chars
      end
      set gsl_76am_pos to gsl_76am_next
    end
    give {ok: yes, text: text.slice(gsl_76am_view, 0, gsl_76am_kept), width: gsl_76am_used}
  end

  to truncate_clean_parts(gsl_76_clean, gsl_76_w)
    if not (is_text(gsl_76_clean)) then
      give {text: "", width: 0}
    end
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
    let gsl_76_am = truncate_ascii_marks_parts(gsl_76_clean, gsl_76_w)
    if gsl_76_am.ok then
      give {text: gsl_76_am.text, width: gsl_76_am.width}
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

  to truncate_text(gsl_76_value, gsl_76_width)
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
    if not (is_text(gsl_77b_clean)) then
      give spaces(gsl_77b_w)
    end
    let gsl_77b_parts = truncate_clean_parts(gsl_77b_clean, gsl_77b_w)
    let gsl_77b_pad = gsl_77b_w - gsl_77b_parts.width
    if gsl_77b_pad > 0 then
      give gsl_77b_parts.text + spaces(gsl_77b_pad)
    end
    give gsl_77b_parts.text
  end

  to fit_text(gsl_77_value, gsl_77_width)
    let gsl_77_w = clamp_whole(gsl_77_width, 0, 0, max_text_width_value())
    if gsl_77_w == 0 then
      give ""
    end
    let gsl_77_limit = label_char_limit(gsl_77_w)
    let gsl_77_clean = sanitize_limited(gsl_77_value, gsl_77_limit)
    give fit_clean_text(gsl_77_clean, gsl_77_w)
  end

  to marker_text(gsl_78_marker)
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

  to marker_blank(gsl_79_marker)
    let gsl_79_m = marker_text(gsl_79_marker)
    give spaces(cell_width_of_clean_text(gsl_79_m))
  end

  to label_cost(gsl_81b_value, gsl_81b_limit)
    if gsl_81b_value is nothing then
      give 0
    end
    let gsl_81b_cap = strict_whole_limit(gsl_81b_limit, max_label_chars_value())
    if gsl_81b_cap <= 0 then
      give 0
    end
    if is_text(gsl_81b_value) then
      let gsl_81b_len = bounded_text_length(gsl_81b_value, gsl_81b_cap)
      if gsl_81b_len > gsl_81b_cap then
        give gsl_81b_cap
      end
      give gsl_81b_len
    end
    if is_number(gsl_81b_value) then
      if not (is_finite_number(gsl_81b_value)) then
        give 0
      end
      let gsl_81b_num = ""
      try
        set gsl_81b_num to to_text(gsl_81b_value)
      catch gsl_81b_err
        give 0
      end
      let gsl_81b_n = length of gsl_81b_num
      if gsl_81b_n > gsl_81b_cap then
        give gsl_81b_cap
      end
      give gsl_81b_n
    end
    if type_of(gsl_81b_value) == "yes/no" then
      if gsl_81b_cap < 4 then
        give gsl_81b_cap
      end
      give 4
    end
    if is_list(gsl_81b_value) or is_record(gsl_81b_value) then
      // Charge the actual bounded coercion cost instead of the entire cap.
      // Quarantined records (coercion returns "") cost zero, and small scalar
      // lists only charge the characters they actually produce.
      let gsl_81b_coerced = ""
      try
        set gsl_81b_coerced to coerce_text_limited(gsl_81b_value, gsl_81b_cap)
      catch gsl_81b_cerr
        give 0
      end
      let gsl_81b_cn = length of gsl_81b_coerced
      if gsl_81b_cn > gsl_81b_cap then
        give gsl_81b_cap
      end
      give gsl_81b_cn
    end
    give 0
  end

  to sanitize_label_capped(gsl_81c_value, gsl_81c_limit)
    let gsl_81c_lim = clamp_whole(gsl_81c_limit, 0, 0, max_label_chars_value())
    let gsl_81c_clean = ""
    let gsl_81c_cost = 0
    try
      set gsl_81c_clean to sanitize_limited(gsl_81c_value, gsl_81c_lim)
      set gsl_81c_cost to label_cost(gsl_81c_value, gsl_81c_lim)
    catch gsl_81c_err
      set gsl_81c_clean to ""
      set gsl_81c_cost to 0
    end
    give {text: gsl_81c_clean, cost: gsl_81c_cost}
  end

  to safe_label_capped(gsl_81_label_fn, gsl_81_index, gsl_81_limit)
    if type_of(gsl_81_label_fn) != "function" then
      give {text: "", cost: 0}
    end
    let gsl_81_lim = clamp_whole(gsl_81_limit, 0, 0, max_label_chars_value())
    let gsl_81_clean = ""
    let gsl_81_cost = 0
    try
      let gsl_81_out = gsl_81_label_fn(gsl_81_index)
      set gsl_81_clean to sanitize_limited(gsl_81_out, gsl_81_lim)
      set gsl_81_cost to label_cost(gsl_81_out, gsl_81_lim)
    catch gsl_81_err
      set gsl_81_clean to ""
      set gsl_81_cost to 0
    end
    give {text: gsl_81_clean, cost: gsl_81_cost}
  end

  to sanitize_row_output_capped(gsl_89o_out, gsl_89o_width, gsl_89o_limit)
    let gsl_89o_lim = clamp_whole(gsl_89o_limit, 0, 0, max_label_chars_value())
    let gsl_89o_w = clamp_whole(gsl_89o_width, 0, 0, max_text_width_value())
    if gsl_89o_lim <= 0 or gsl_89o_w <= 0 then
      give {text: "", cost: 0}
    end
    let gsl_89o_probe_len = gsl_89o_w
    if gsl_89o_probe_len > gsl_89o_lim then
      set gsl_89o_probe_len to gsl_89o_lim
    end
    let gsl_89o_len = 0
    if is_text(gsl_89o_out) then
      set gsl_89o_len to bounded_text_length(gsl_89o_out, gsl_89o_lim)
    end
    if is_text(gsl_89o_out) and gsl_89o_w > 0 then
      // Only take the unchanged fast path when the entire input fits inside
      // both the cell width and character budget. Slicing before validating
      // could drop trailing combining marks/ZWJ joiners at the boundary or
      // hide unsafe codepoints immediately beyond it.
      if gsl_89o_len <= gsl_89o_probe_len then
        if is_printable_ascii_text(gsl_89o_out) then
          give {text: gsl_89o_out, cost: gsl_89o_len}
        end
        if is_plain_safe_text(gsl_89o_out) then
          if cell_width_of_clean_text(gsl_89o_out) <= gsl_89o_w then
            give {text: gsl_89o_out, cost: gsl_89o_len}
          end
        end
      end
    end
    // For long labels, the first lim characters are enough once they are
    // printable ASCII or plain-safe base characters: no later mark/control
    // can change that prefix, and trim_text_chars would cut at lim anyway.
    if is_text(gsl_89o_out) then
      if gsl_89o_lim > 0 and gsl_89o_len > gsl_89o_lim then
        if prefix_cut_at_cluster_boundary(gsl_89o_out, gsl_89o_lim) then
          let gsl_89o_head = text.slice(gsl_89o_out, 0, gsl_89o_lim)
          if is_printable_ascii_text(gsl_89o_head) then
            if length of gsl_89o_head <= gsl_89o_w then
              give {text: gsl_89o_head, cost: gsl_89o_lim}
            end
          end
          if is_plain_safe_text(gsl_89o_head) then
            if cell_width_of_clean_text(gsl_89o_head) <= gsl_89o_w then
              give {text: gsl_89o_head, cost: gsl_89o_lim}
            end
          end
        end
      end
    end
    let gsl_89o_raw = gsl_89o_out
    if is_text(gsl_89o_out) then
      if gsl_89o_len > gsl_89o_lim then
        let gsl_89o_ingress = max_sanitize_ingress_chars_value()
        if bounded_text_length(gsl_89o_out, gsl_89o_ingress) > gsl_89o_ingress then
          set gsl_89o_raw to grapheme_safe_prefix(gsl_89o_out, gsl_89o_lim)
        end
      end
    end
    let gsl_89o_res = sanitize_label_capped(gsl_89o_raw, gsl_89o_lim)
    let gsl_89o_text = gsl_89o_res.text
    if is_text(gsl_89o_text) then
      if cell_width_of_clean_text(gsl_89o_text) > gsl_89o_w then
        set gsl_89o_text to truncate_clean_parts(gsl_89o_text, gsl_89o_w).text
      end
    else
      set gsl_89o_text to ""
    end
    give {text: gsl_89o_text, cost: gsl_89o_res.cost}
  end

  to sanitize_row_value_capped(gsl_89v_value, gsl_89v_width, gsl_89v_limit)
    let gsl_89v_res = sanitize_row_output_capped(gsl_89v_value, gsl_89v_width, gsl_89v_limit)
    give {text: gsl_89v_res.text, cost: gsl_89v_res.cost}
  end

  to frame_row_input_budget(gsl_fib_row_budget)
    let gsl_fib_budget = clamp_whole(gsl_fib_row_budget, 0, 0, max_label_chars_value())
    let gsl_fib_value = gsl_fib_budget * 4 + 128
    if gsl_fib_value > max_label_chars_value() then
      set gsl_fib_value to max_label_chars_value()
    end
    give gsl_fib_value
  end

  to sanitize_row_output_budgeted(gsl_89b_out, gsl_89b_width, gsl_89b_limit, gsl_89b_input_budget)
    let gsl_89b_lim = clamp_whole(gsl_89b_limit, 0, 0, max_label_chars_value())
    let gsl_89b_cap = clamp_whole(gsl_89b_input_budget, 0, 0, max_label_chars_value())
    let gsl_89b_w = clamp_whole(gsl_89b_width, 0, 0, max_text_width_value())
    if gsl_89b_lim <= 0 or gsl_89b_cap <= 0 or gsl_89b_w <= 0 then
      give {text: "", cost: 0, used: 0}
    end
    if not (is_text(gsl_89b_out)) then
      let gsl_89b_direct = sanitize_label_capped(gsl_89b_out, gsl_89b_lim)
      let gsl_89b_text = gsl_89b_direct.text
      if is_text(gsl_89b_text) then
        if cell_width_of_clean_text(gsl_89b_text) > gsl_89b_w then
          set gsl_89b_text to truncate_clean_parts(gsl_89b_text, gsl_89b_w).text
        end
      else
        set gsl_89b_text to ""
      end
      let gsl_89b_charge = gsl_89b_direct.cost
      if gsl_89b_charge > gsl_89b_cap then
        set gsl_89b_charge to gsl_89b_cap
      end
      if gsl_89b_charge < 0 then
        set gsl_89b_charge to 0
      end
      // Canonical accounting: cost and used are the same input/scan charge.
      give {text: gsl_89b_text, cost: gsl_89b_charge, used: gsl_89b_charge}
    end
    let gsl_89b_scan_cap = gsl_89b_cap
    if gsl_89b_scan_cap > gsl_89b_lim then
      set gsl_89b_scan_cap to gsl_89b_lim
    end
    if gsl_89b_scan_cap <= 0 then
      give {text: "", cost: 0, used: 0}
    end
    let gsl_89b_len = bounded_text_length(gsl_89b_out, gsl_89b_scan_cap)
    let gsl_89b_probe_len = gsl_89b_w
    if gsl_89b_probe_len > gsl_89b_scan_cap then
      set gsl_89b_probe_len to gsl_89b_scan_cap
    end
    if gsl_89b_len <= gsl_89b_probe_len then
      if is_printable_ascii_text(gsl_89b_out) then
        give {text: gsl_89b_out, cost: gsl_89b_len, used: gsl_89b_len}
      end
      if is_plain_safe_text(gsl_89b_out) then
        if cell_width_of_clean_text(gsl_89b_out) <= gsl_89b_w then
          give {text: gsl_89b_out, cost: gsl_89b_len, used: gsl_89b_len}
        end
      end
    end
    if gsl_89b_len > gsl_89b_scan_cap then
      if prefix_cut_at_cluster_boundary(gsl_89b_out, gsl_89b_scan_cap) then
        let gsl_89b_head = text.slice(gsl_89b_out, 0, gsl_89b_scan_cap)
        if is_printable_ascii_text(gsl_89b_head) then
          let gsl_89b_ascii = gsl_89b_head
          if length of gsl_89b_ascii > gsl_89b_w then
            set gsl_89b_ascii to text.slice(gsl_89b_ascii, 0, gsl_89b_w)
          end
          give {text: gsl_89b_ascii, cost: gsl_89b_scan_cap, used: gsl_89b_scan_cap}
        end
        if is_plain_safe_text(gsl_89b_head) then
          let gsl_89b_plain_w = plain_safe_uniform_width(gsl_89b_head)
          let gsl_89b_head_w = 0
          if gsl_89b_plain_w > 0 then
            set gsl_89b_head_w to gsl_89b_plain_w * length of gsl_89b_head
          else
            set gsl_89b_head_w to cell_width_of_clean_text(gsl_89b_head)
          end
          if gsl_89b_head_w <= gsl_89b_w then
            give {text: gsl_89b_head, cost: gsl_89b_scan_cap, used: gsl_89b_scan_cap}
          end
          give {text: truncate_clean_parts(gsl_89b_head, gsl_89b_w).text, cost: gsl_89b_scan_cap, used: gsl_89b_scan_cap}
        end
      end
    end
    // Bound ingress and charge to the same canonical scan cap. The caller
    // deducts `used` from the frame-wide budget, so cost/used must match the
    // actual bounded input consumed (never less than the sliced/scanned work).
    let gsl_89b_raw = gsl_89b_out
    if gsl_89b_len > gsl_89b_scan_cap then
      set gsl_89b_raw to grapheme_safe_prefix(gsl_89b_out, gsl_89b_scan_cap)
    end
    let gsl_89b_res = sanitize_label_capped(gsl_89b_raw, gsl_89b_lim)
    let gsl_89b_text = gsl_89b_res.text
    if is_text(gsl_89b_text) then
      if cell_width_of_clean_text(gsl_89b_text) > gsl_89b_w then
        set gsl_89b_text to truncate_clean_parts(gsl_89b_text, gsl_89b_w).text
      end
    else
      set gsl_89b_text to ""
    end
    let gsl_89b_charge = gsl_89b_len
    if gsl_89b_charge > gsl_89b_scan_cap then
      set gsl_89b_charge to gsl_89b_scan_cap
    end
    if gsl_89b_charge < 0 then
      set gsl_89b_charge to 0
    end
    give {text: gsl_89b_text, cost: gsl_89b_charge, used: gsl_89b_charge}
  end

  to sanitize_row_value_budgeted(gsl_89vb_value, gsl_89vb_width, gsl_89vb_limit, gsl_89vb_input_budget)
    give sanitize_row_output_budgeted(gsl_89vb_value, gsl_89vb_width, gsl_89vb_limit, gsl_89vb_input_budget)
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
      set gsl_89_cost to 0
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
    if not (is_text(gsl_88g_text)) then
      give ""
    end
    let gsl_88g_lim = clamp_whole(gsl_88g_max, 0, 0, max_frame_text_chars_value())
    if gsl_88g_lim <= 0 then
      give ""
    end
    if bounded_text_length(gsl_88g_text, gsl_88g_lim) <= gsl_88g_lim then
      give gsl_88g_text
    end
    // Only materialize grapheme clusters in a bounded window covering the
    // requested character limit plus one maximum-size legal cluster.
    let gsl_88g_window = gsl_88g_lim + max_grapheme_cluster_codepoints_value()
    let gsl_88g_avail = bounded_text_length(gsl_88g_text, gsl_88g_window)
    if gsl_88g_avail > gsl_88g_window then
      set gsl_88g_avail to gsl_88g_window
    end
    let gsl_88g_view = text.slice(gsl_88g_text, 0, gsl_88g_avail)
    let gsl_88g_clusters = text.graphemes(gsl_88g_view)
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
    // Distribute the frame-wide character budget across visible rows so every
    // row is populated while the aggregate text emitted by a frame stays
    // bounded even for pathologically dense grapheme clusters.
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

  to tui_row(gsl_80_index, gsl_80_label, gsl_80_selected, gsl_80_width, gsl_80_marker)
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

  to tui_rows_with(items, state, width, marker)
    let gsl_50_s = clamp_state(state)
    let gsl_50_window = visible_range(gsl_50_s)
    let gsl_50_w = clamp_whole(width, 0, 0, max_text_width_value())
    let gsl_50_rows = []
    if gsl_50_s.height == 0 then
      give gsl_50_rows
    end
    let gsl_50_span = gsl_50_window.count
    if gsl_50_s.height > gsl_50_span then
      set gsl_50_span to gsl_50_s.height
    end
    let gsl_50_available = 0
    if is_list(items) then
      set gsl_50_available to length of items
    end
    let gsl_50_m = marker_text(marker)
    let gsl_50_mc = cell_width_of_clean_text(gsl_50_m)
    let gsl_50_limit = label_char_limit(gsl_50_w - gsl_50_mc)
    let gsl_50_row_offset = 0
    let gsl_50_idx = gsl_50_window.start
    let gsl_50_cache_valid = no
    let gsl_50_cache_key_text = ""
    let gsl_50_cache_key_len = -1
    let gsl_50_cache_key_cap = -1
    let gsl_50_cache_limit = -1
    let gsl_50_cache_row_budget = -1
    let gsl_50_cache_truncated = no
    let gsl_50_cache_text = ""
    let gsl_50_row_cache_valid = no
    let gsl_50_row_cache_text = ""
    let gsl_50_content_w = gsl_50_w - gsl_50_mc
    let gsl_50_budget = frame_row_char_budget(gsl_50_s.height)
    let gsl_50_remaining = max_frame_text_chars_value()
    if gsl_50_limit > gsl_50_budget then
      set gsl_50_limit to gsl_50_budget
    end
    while gsl_50_row_offset < gsl_50_span
      let gsl_50_row_budget = gsl_50_budget
      if gsl_50_remaining < gsl_50_row_budget then
        set gsl_50_row_budget to gsl_50_remaining
      end
      let gsl_50_input_budget = frame_row_input_budget(gsl_50_row_budget)
      let gsl_50_label = ""
      let gsl_50_selected_row = no
      if is_number(gsl_50_s.selected) then
        if gsl_50_s.selected == gsl_50_idx then
          set gsl_50_selected_row to yes
        end
      end
      let gsl_50_use_row_cache = no
      let gsl_50_cached_row = ""
      let gsl_50_refresh_row_cache = no
      if gsl_50_w > 0 and gsl_50_idx < gsl_50_s.total and gsl_50_idx < gsl_50_available then
        let gsl_50_raw = items[gsl_50_idx]
        let gsl_50_key_cap = row_cache_key_cap(gsl_50_row_budget, gsl_50_limit, gsl_50_input_budget)
        let gsl_50_ident = row_cache_identity(gsl_50_raw, gsl_50_key_cap)
        let gsl_50_cacheable = gsl_50_ident.usable
        let gsl_50_key_len = gsl_50_ident.key_len
        let gsl_50_key_text = gsl_50_ident.key_text
        let gsl_50_truncated = gsl_50_ident.truncated
        let gsl_50_cache_match = no
        if gsl_50_cacheable and gsl_50_cache_valid and gsl_50_cache_limit == gsl_50_limit and gsl_50_cache_row_budget == gsl_50_row_budget and gsl_50_cache_key_cap == gsl_50_key_cap and gsl_50_cache_key_len == gsl_50_key_len and gsl_50_cache_truncated == gsl_50_truncated and gsl_50_cache_key_text == gsl_50_key_text then
          set gsl_50_cache_match to yes
        end
        if gsl_50_cache_match then
          set gsl_50_label to gsl_50_cache_text
          if not gsl_50_selected_row and gsl_50_row_cache_valid then
            set gsl_50_use_row_cache to yes
            set gsl_50_cached_row to gsl_50_row_cache_text
          end
        else
          let gsl_50_res = sanitize_row_value_budgeted(gsl_50_raw, gsl_50_content_w, gsl_50_limit, gsl_50_input_budget)
          set gsl_50_label to gsl_50_res.text
          if gsl_50_cacheable then
            set gsl_50_cache_valid to yes
            set gsl_50_cache_key_text to gsl_50_key_text
            set gsl_50_cache_key_len to gsl_50_key_len
            set gsl_50_cache_key_cap to gsl_50_key_cap
            set gsl_50_cache_limit to gsl_50_limit
            set gsl_50_cache_row_budget to gsl_50_row_budget
            set gsl_50_cache_truncated to gsl_50_truncated
            set gsl_50_cache_text to gsl_50_label
            set gsl_50_refresh_row_cache to yes
          else
            set gsl_50_cache_valid to no
            set gsl_50_row_cache_valid to no
          end
        end
      end
      let gsl_50_row_text = ""
      if gsl_50_use_row_cache then
        set gsl_50_row_text to gsl_50_cached_row
      else
        let gsl_50_row = tui_row_budgeted(gsl_50_idx, gsl_50_label, gsl_50_s.selected, gsl_50_w, gsl_50_m, gsl_50_mc, gsl_50_row_budget)
        set gsl_50_row_text to gsl_50_row.text
        if gsl_50_refresh_row_cache then
          if gsl_50_selected_row then
            set gsl_50_row_cache_valid to no
          else
            set gsl_50_row_cache_valid to yes
            set gsl_50_row_cache_text to gsl_50_row_text
          end
        end
      end
      set gsl_50_rows to push(gsl_50_rows, gsl_50_row_text)
      if length of gsl_50_row_text > 0 then
        set gsl_50_remaining to gsl_50_remaining - length of gsl_50_row_text
        if gsl_50_remaining < 0 then
          set gsl_50_remaining to 0
        end
      end
      set gsl_50_idx to gsl_50_idx + 1
      set gsl_50_row_offset to gsl_50_row_offset + 1
    end
    give gsl_50_rows
  end

  to tui_rows(items, state, width)
    give tui_rows_with(items, state, width, "> ")
  end

  to tui_rows_virtual_with(state, width, marker, label_fn)
    let gsl_52_s = clamp_state(state)
    let gsl_52_window = visible_range(gsl_52_s)
    let gsl_52_w = clamp_whole(width, 0, 0, max_text_width_value())
    let gsl_52_rows = []
    if gsl_52_s.height == 0 then
      give gsl_52_rows
    end
    let gsl_52_span = gsl_52_window.count
    if gsl_52_s.height > gsl_52_span then
      set gsl_52_span to gsl_52_s.height
    end
    let gsl_52_m = marker_text(marker)
    let gsl_52_mc = cell_width_of_clean_text(gsl_52_m)
    let gsl_52_limit = label_char_limit(gsl_52_w - gsl_52_mc)
    let gsl_52_row_offset = 0
    let gsl_52_idx = gsl_52_window.start
    let gsl_52_cache_valid = no
    let gsl_52_cache_key_text = ""
    let gsl_52_cache_key_len = -1
    let gsl_52_cache_key_cap = -1
    let gsl_52_cache_limit = -1
    let gsl_52_cache_row_budget = -1
    let gsl_52_cache_truncated = no
    let gsl_52_cache_text = ""
    let gsl_52_row_cache_valid = no
    let gsl_52_row_cache_text = ""
    let gsl_52_content_w = gsl_52_w - gsl_52_mc
    let gsl_52_budget = frame_row_char_budget(gsl_52_s.height)
    let gsl_52_remaining = max_frame_text_chars_value()
    if gsl_52_limit > gsl_52_budget then
      set gsl_52_limit to gsl_52_budget
    end
    let gsl_52_callable = type_of(label_fn) == "function"
    while gsl_52_row_offset < gsl_52_span
      let gsl_52_row_budget = gsl_52_budget
      if gsl_52_remaining < gsl_52_row_budget then
        set gsl_52_row_budget to gsl_52_remaining
      end
      let gsl_52_input_budget = frame_row_input_budget(gsl_52_row_budget)
      let gsl_52_label = ""
      let gsl_52_selected_row = no
      if is_number(gsl_52_s.selected) then
        if gsl_52_s.selected == gsl_52_idx then
          set gsl_52_selected_row to yes
        end
      end
      let gsl_52_use_row_cache = no
      let gsl_52_cached_row = ""
      let gsl_52_refresh_row_cache = no
      if gsl_52_w > 0 and gsl_52_idx < gsl_52_s.total and gsl_52_callable then
        let gsl_52_out = nothing
        let gsl_52_failed = no
        try
          set gsl_52_out to label_fn(gsl_52_idx)
        catch gsl_52_err
          set gsl_52_failed to yes
        end
        if not gsl_52_failed then
          let gsl_52_key_cap = row_cache_key_cap(gsl_52_row_budget, gsl_52_limit, gsl_52_input_budget)
          let gsl_52_ident = row_cache_identity(gsl_52_out, gsl_52_key_cap)
          let gsl_52_cacheable = gsl_52_ident.usable
          let gsl_52_key_len = gsl_52_ident.key_len
          let gsl_52_key_text = gsl_52_ident.key_text
          let gsl_52_truncated = gsl_52_ident.truncated
          let gsl_52_cache_match = no
          if gsl_52_cacheable and gsl_52_cache_valid and gsl_52_cache_limit == gsl_52_limit and gsl_52_cache_row_budget == gsl_52_row_budget and gsl_52_cache_key_cap == gsl_52_key_cap and gsl_52_cache_key_len == gsl_52_key_len and gsl_52_cache_truncated == gsl_52_truncated and gsl_52_cache_key_text == gsl_52_key_text then
            set gsl_52_cache_match to yes
          end
          if gsl_52_cache_match then
            set gsl_52_label to gsl_52_cache_text
            if not gsl_52_selected_row and gsl_52_row_cache_valid then
              set gsl_52_use_row_cache to yes
              set gsl_52_cached_row to gsl_52_row_cache_text
            end
          else
            let gsl_52_res = sanitize_row_output_budgeted(gsl_52_out, gsl_52_content_w, gsl_52_limit, gsl_52_input_budget)
            set gsl_52_label to gsl_52_res.text
            if gsl_52_cacheable then
              set gsl_52_cache_valid to yes
              set gsl_52_cache_key_text to gsl_52_key_text
              set gsl_52_cache_key_len to gsl_52_key_len
              set gsl_52_cache_key_cap to gsl_52_key_cap
              set gsl_52_cache_limit to gsl_52_limit
              set gsl_52_cache_row_budget to gsl_52_row_budget
              set gsl_52_cache_truncated to gsl_52_truncated
              set gsl_52_cache_text to gsl_52_label
              set gsl_52_refresh_row_cache to yes
            else
              set gsl_52_cache_valid to no
              set gsl_52_row_cache_valid to no
            end
          end
        end
      end
      let gsl_52_row_text = ""
      if gsl_52_use_row_cache then
        set gsl_52_row_text to gsl_52_cached_row
      else
        let gsl_52_row = tui_row_budgeted(gsl_52_idx, gsl_52_label, gsl_52_s.selected, gsl_52_w, gsl_52_m, gsl_52_mc, gsl_52_row_budget)
        set gsl_52_row_text to gsl_52_row.text
        if gsl_52_refresh_row_cache then
          if gsl_52_selected_row then
            set gsl_52_row_cache_valid to no
          else
            set gsl_52_row_cache_valid to yes
            set gsl_52_row_cache_text to gsl_52_row_text
          end
        end
      end
      set gsl_52_rows to push(gsl_52_rows, gsl_52_row_text)
      if length of gsl_52_row_text > 0 then
        set gsl_52_remaining to gsl_52_remaining - length of gsl_52_row_text
        if gsl_52_remaining < 0 then
          set gsl_52_remaining to 0
        end
      end
      set gsl_52_idx to gsl_52_idx + 1
      set gsl_52_row_offset to gsl_52_row_offset + 1
    end
    give gsl_52_rows
  end

  to tui_rows_virtual(state, width, label_fn)
    give tui_rows_virtual_with(state, width, "> ", label_fn)
  end

  to render_tui_with(items, state, width, marker)
    let gsl_54_rows = tui_rows_with(items, state, width, marker)
    if length of gsl_54_rows == 0 then
      give ""
    end
    give join(gsl_54_rows, "\n")
  end

  to render_tui(items, state, width)
    give render_tui_with(items, state, width, "> ")
  end

  to render_tui_virtual_with(state, width, marker, label_fn)
    let gsl_56_rows = tui_rows_virtual_with(state, width, marker, label_fn)
    if length of gsl_56_rows == 0 then
      give ""
    end
    give join(gsl_56_rows, "\n")
  end

  to render_tui_virtual(state, width, label_fn)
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

  to sanitize_layout(layout)
    let gsl_59_source = layout
    if not (is_record(gsl_59_source)) then
      set gsl_59_source to {}
    end
    // Read every layout field defensively: host records may omit fields or
    // throw on access, and a malformed record must normalize each field to its
    // fail-closed fallback rather than aborting layout, render, or hit-test.
    let gsl_59_raw_x = nothing
    let gsl_59_raw_y = nothing
    let gsl_59_raw_width = nothing
    let gsl_59_raw_padding = nothing
    let gsl_59_raw_gap = nothing
    let gsl_59_raw_scrollbar_width = nothing
    let gsl_59_raw_scrollbar = nothing
    let gsl_59_raw_background = nothing
    let gsl_59_raw_row_background = nothing
    let gsl_59_raw_alternate_background = nothing
    let gsl_59_raw_selected_background = nothing
    let gsl_59_raw_text_color = nothing
    let gsl_59_raw_selected_text_color = nothing
    let gsl_59_raw_track = nothing
    let gsl_59_raw_thumb = nothing
    let gsl_59_raw_marker = nothing
    try
      set gsl_59_raw_x to gsl_59_source.x
    catch gsl_59_x_err
      set gsl_59_raw_x to nothing
    end
    try
      set gsl_59_raw_y to gsl_59_source.y
    catch gsl_59_y_err
      set gsl_59_raw_y to nothing
    end
    try
      set gsl_59_raw_width to gsl_59_source.width
    catch gsl_59_width_err
      set gsl_59_raw_width to nothing
    end
    try
      set gsl_59_raw_padding to gsl_59_source.padding
    catch gsl_59_padding_err
      set gsl_59_raw_padding to nothing
    end
    try
      set gsl_59_raw_gap to gsl_59_source.gap
    catch gsl_59_gap_err
      set gsl_59_raw_gap to nothing
    end
    try
      set gsl_59_raw_scrollbar_width to gsl_59_source.scrollbar_width
    catch gsl_59_scrollbar_width_err
      set gsl_59_raw_scrollbar_width to nothing
    end
    try
      set gsl_59_raw_scrollbar to gsl_59_source.scrollbar
    catch gsl_59_scrollbar_err
      set gsl_59_raw_scrollbar to nothing
    end
    try
      set gsl_59_raw_background to gsl_59_source.background
    catch gsl_59_background_err
      set gsl_59_raw_background to nothing
    end
    try
      set gsl_59_raw_row_background to gsl_59_source.row_background
    catch gsl_59_row_background_err
      set gsl_59_raw_row_background to nothing
    end
    try
      set gsl_59_raw_alternate_background to gsl_59_source.alternate_background
    catch gsl_59_alternate_background_err
      set gsl_59_raw_alternate_background to nothing
    end
    try
      set gsl_59_raw_selected_background to gsl_59_source.selected_background
    catch gsl_59_selected_background_err
      set gsl_59_raw_selected_background to nothing
    end
    try
      set gsl_59_raw_text_color to gsl_59_source.text_color
    catch gsl_59_text_color_err
      set gsl_59_raw_text_color to nothing
    end
    try
      set gsl_59_raw_selected_text_color to gsl_59_source.selected_text_color
    catch gsl_59_selected_text_color_err
      set gsl_59_raw_selected_text_color to nothing
    end
    try
      set gsl_59_raw_track to gsl_59_source.scrollbar_track_color
    catch gsl_59_track_err
      set gsl_59_raw_track to nothing
    end
    try
      set gsl_59_raw_thumb to gsl_59_source.scrollbar_thumb_color
    catch gsl_59_thumb_err
      set gsl_59_raw_thumb to nothing
    end
    try
      set gsl_59_raw_marker to gsl_59_source.marker
    catch gsl_59_marker_err
      set gsl_59_raw_marker to nothing
    end
    let gsl_59_x = clamp_whole(gsl_59_raw_x, 0, 0 - max_coord_value(), max_coord_value())
    let gsl_59_y = clamp_whole(gsl_59_raw_y, 0, 0 - max_coord_value(), max_coord_value())
    let gsl_59_width = clamp_whole(gsl_59_raw_width, 320, 0, max_frame_width_value())
    let gsl_59_padding = clamp_whole(gsl_59_raw_padding, 2, 0, 64)
    let gsl_59_gap = clamp_whole(gsl_59_raw_gap, 2, 0, 64)
    let gsl_59_scrollbar_width = clamp_whole(gsl_59_raw_scrollbar_width, 6, 0, 64)
    let gsl_59_show_bar = yes
    if not (gsl_59_raw_scrollbar is nothing) then
      if gsl_59_raw_scrollbar == no then
        set gsl_59_show_bar to no
      end
    end
    let gsl_59_bg = color_or(gsl_59_raw_background, "#101418")
    let gsl_59_row_bg = color_or(gsl_59_raw_row_background, "#101418")
    let gsl_59_alt_bg = color_or(gsl_59_raw_alternate_background, "#161c22")
    let gsl_59_selected_bg = color_or(gsl_59_raw_selected_background, "#2b6cb0")
    let gsl_59_fg = color_or(gsl_59_raw_text_color, "#e6edf3")
    let gsl_59_selected_fg = color_or(gsl_59_raw_selected_text_color, "#ffffff")
    let gsl_59_track_color = color_or(gsl_59_raw_track, "#222a33")
    let gsl_59_thumb_color = color_or(gsl_59_raw_thumb, "#4a5568")
    let gsl_59_marker = marker_text(gsl_59_raw_marker)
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
    if gsl_geo_h > 0 and gsl_geo_row_h > gsl_geo_h then
      set gsl_geo_row_h to gsl_geo_h
    end
    give {width: gsl_geo_w, height: gsl_geo_h, row_height: gsl_geo_row_h}
  end

  to frame_geometry(state, layout)
    let gsl_geo_s = clamp_state(state)
    let gsl_geo_lay = sanitize_layout(layout)
    give compute_frame_geometry(gsl_geo_s, gsl_geo_lay)
  end

  to rendered_rows_extent(gsl_rre_s, gsl_rre_geo)
    // Actual pixel extent of rendered row slots. Uses logical row coverage
    // (count * row_height) capped to frame height. Pixel-cap slack below the
    // last logical row is not a row and must not hit-test.
    if gsl_rre_s.total == 0 or gsl_rre_s.height == 0 or gsl_rre_geo.row_height <= 0 then
      give 0
    end
    let gsl_rre_window = visible_range(gsl_rre_s)
    if gsl_rre_window.count <= 0 then
      give 0
    end
    let gsl_rre_h = gsl_rre_window.count * gsl_rre_geo.row_height
    if gsl_rre_h > gsl_rre_geo.height then
      set gsl_rre_h to gsl_rre_geo.height
    end
    if gsl_rre_h < 0 then
      set gsl_rre_h to 0
    end
    give gsl_rre_h
  end

  to index_at_y_in_layout(state, y, layout)
    let gsl_39_s = clamp_state(state)
    let gsl_39_lay = sanitize_layout(layout)
    let gsl_39_geo = compute_frame_geometry(gsl_39_s, gsl_39_lay)
    if gsl_39_s.total == 0 or gsl_39_s.height == 0 then
      give nothing
    end
    if gsl_39_geo.width <= 0 or gsl_39_geo.height <= 0 or gsl_39_geo.row_height <= 0 then
      give nothing
    end
    if not (is_finite_number(y)) then
      give nothing
    end
    // Hit testing accepts screen-absolute coordinates matching the frame
    // command stream (which places the frame at layout.x/layout.y). Only map
    // coordinates that fall within the logical rendered row extent
    // (count * row_height, capped to frame). Pixel-cap/partial-window slack
    // below that extent is blank and must not hit the last item.
    let gsl_39_limit_h = rendered_rows_extent(gsl_39_s, gsl_39_geo)
    let gsl_39_local_y = y - gsl_39_lay.y
    if gsl_39_local_y < 0 or gsl_39_local_y >= gsl_39_limit_h then
      give nothing
    end
    let gsl_39_row = floor(gsl_39_local_y / gsl_39_geo.row_height)
    if gsl_39_row < 0 then
      give nothing
    end
    let gsl_39_window = visible_range(gsl_39_s)
    if gsl_39_row >= gsl_39_window.count then
      give nothing
    end
    let gsl_39_idx = gsl_39_s.scroll_top + gsl_39_row
    if gsl_39_idx < 0 or gsl_39_idx >= gsl_39_s.total then
      give nothing
    end
    give gsl_39_idx
  end

  to index_at_y(state, y)
    give index_at_y_in_layout(state, y, {})
  end

  to y_for_index_in_layout(state, index, layout)
    let gsl_40_s = clamp_state(state)
    let gsl_40_lay = sanitize_layout(layout)
    let gsl_40_geo = compute_frame_geometry(gsl_40_s, gsl_40_lay)
    if gsl_40_s.total == 0 or gsl_40_s.height == 0 then
      give nothing
    end
    if gsl_40_geo.width <= 0 or gsl_40_geo.height <= 0 or gsl_40_geo.row_height <= 0 then
      give nothing
    end
    if not (is_finite_number(index)) then
      give nothing
    end
    if index < 0 then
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

  to y_for_index(state, index)
    give y_for_index_in_layout(state, index, {})
  end

  to scrollbar_frame_info(state, layout)
    let gsl_sfi_s = clamp_state(state)
    let gsl_sfi_lay = sanitize_layout(layout)
    let gsl_sfi_geo = compute_frame_geometry(gsl_sfi_s, gsl_sfi_lay)
    let gsl_sfi_fw = gsl_sfi_geo.width
    let gsl_sfi_fh = gsl_sfi_geo.height
    let gsl_sfi_sbw = 0
    if gsl_sfi_fw > 0 and gsl_sfi_fh > 0 and gsl_sfi_lay.show_bar == yes then
      if gsl_sfi_s.total > gsl_sfi_s.height and gsl_sfi_lay.scrollbar_width > 0 then
        if gsl_sfi_fw > gsl_sfi_lay.scrollbar_width + gsl_sfi_lay.gap then
          set gsl_sfi_sbw to gsl_sfi_lay.scrollbar_width
        end
      end
    end
    let gsl_sfi_gapw = 0
    if gsl_sfi_sbw > 0 then
      set gsl_sfi_gapw to gsl_sfi_lay.gap
    end
    let gsl_sfi_roww = gsl_sfi_fw - gsl_sfi_sbw - gsl_sfi_gapw
    if gsl_sfi_roww < 0 then
      set gsl_sfi_roww to 0
    end
    let gsl_sfi_bar = scrollbar(gsl_sfi_s)
    let gsl_sfi_sbx = gsl_sfi_lay.x + gsl_sfi_fw - gsl_sfi_sbw
    let gsl_sfi_trackh = gsl_sfi_fh
    if gsl_sfi_sbw <= 0 then
      set gsl_sfi_trackh to 0
    end
    let gsl_sfi_thumbh = 0
    let gsl_sfi_thumbx = gsl_sfi_sbx
    let gsl_sfi_thumby = gsl_sfi_lay.y
    let gsl_sfi_travel = 0
    if gsl_sfi_sbw > 0 and gsl_sfi_bar.needed and gsl_sfi_fh > 0 then
      set gsl_sfi_thumbh to 1
      if gsl_sfi_bar.track > 0 then
        set gsl_sfi_thumbh to floor((gsl_sfi_fh * gsl_sfi_bar.thumb_size) / gsl_sfi_bar.track)
      end
      if gsl_sfi_thumbh < 1 then
        set gsl_sfi_thumbh to 1
      end
      if gsl_sfi_thumbh > gsl_sfi_fh then
        set gsl_sfi_thumbh to gsl_sfi_fh
      end
      set gsl_sfi_travel to gsl_sfi_fh - gsl_sfi_thumbh
      let gsl_sfi_denom = gsl_sfi_bar.track - gsl_sfi_bar.thumb_size
      let gsl_sfi_startpx = 0
      if gsl_sfi_denom > 0 then
        set gsl_sfi_startpx to floor((gsl_sfi_travel * gsl_sfi_bar.thumb_start) / gsl_sfi_denom)
      end
      if gsl_sfi_startpx < 0 then
        set gsl_sfi_startpx to 0
      end
      if gsl_sfi_startpx > gsl_sfi_travel then
        set gsl_sfi_startpx to gsl_sfi_travel
      end
      set gsl_sfi_thumby to gsl_sfi_lay.y + gsl_sfi_startpx
      let gsl_sfi_bottom = gsl_sfi_lay.y + gsl_sfi_fh
      if gsl_sfi_thumby + gsl_sfi_thumbh > gsl_sfi_bottom then
        set gsl_sfi_thumby to gsl_sfi_bottom - gsl_sfi_thumbh
      end
      if gsl_sfi_thumby < gsl_sfi_lay.y then
        set gsl_sfi_thumby to gsl_sfi_lay.y
        set gsl_sfi_thumbh to gsl_sfi_fh
      end
      if gsl_sfi_thumbh < 0 then
        set gsl_sfi_thumbh to 0
      end
    end
    let gsl_sfi_max = max_scroll(gsl_sfi_s)
    give {state: gsl_sfi_s, layout: gsl_sfi_lay, geo: gsl_sfi_geo, frame_x: gsl_sfi_lay.x, frame_y: gsl_sfi_lay.y, frame_width: gsl_sfi_fw, frame_height: gsl_sfi_fh, row_width: gsl_sfi_roww, sb_width: gsl_sfi_sbw, sb_x: gsl_sfi_sbx, bar: gsl_sfi_bar, track_x: gsl_sfi_sbx, track_y: gsl_sfi_lay.y, track_width: gsl_sfi_sbw, track_height: gsl_sfi_trackh, thumb_x: gsl_sfi_thumbx, thumb_y: gsl_sfi_thumby, thumb_width: gsl_sfi_sbw, thumb_height: gsl_sfi_thumbh, thumb_travel: gsl_sfi_travel, max_scroll: gsl_sfi_max}
  end

  to scrollbar_regions_in_layout(state, layout)
    let gsl_sbr_i = scrollbar_frame_info(state, layout)
    let gsl_sbr_needed = no
    if gsl_sbr_i.sb_width > 0 and gsl_sbr_i.bar.needed then
      set gsl_sbr_needed to yes
    end
    give {needed: gsl_sbr_needed, frame: {x: gsl_sbr_i.frame_x, y: gsl_sbr_i.frame_y, width: gsl_sbr_i.frame_width, height: gsl_sbr_i.frame_height, row_width: gsl_sbr_i.row_width}, track: {x: gsl_sbr_i.track_x, y: gsl_sbr_i.track_y, width: gsl_sbr_i.track_width, height: gsl_sbr_i.track_height}, thumb: {x: gsl_sbr_i.thumb_x, y: gsl_sbr_i.thumb_y, width: gsl_sbr_i.thumb_width, height: gsl_sbr_i.thumb_height}, x: gsl_sbr_i.track_x, y: gsl_sbr_i.track_y, width: gsl_sbr_i.track_width, height: gsl_sbr_i.track_height, scrollbar: gsl_sbr_i.bar, max_scroll: gsl_sbr_i.max_scroll}
  end

  to scrollbar_regions(state)
    give scrollbar_regions_in_layout(state, {})
  end

  to scrollbar_hit_in_layout(state, x, y, layout)
    let gsl_sbh_i = scrollbar_frame_info(state, layout)
    let gsl_sbh_none = {hit: no, region: "none", on_thumb: no, on_track: no, x: x, y: y, scroll_top: gsl_sbh_i.state.scroll_top, max_scroll: gsl_sbh_i.max_scroll, track: {x: gsl_sbh_i.track_x, y: gsl_sbh_i.track_y, width: gsl_sbh_i.track_width, height: gsl_sbh_i.track_height}, thumb: {x: gsl_sbh_i.thumb_x, y: gsl_sbh_i.thumb_y, width: gsl_sbh_i.thumb_width, height: gsl_sbh_i.thumb_height}}
    if gsl_sbh_i.sb_width <= 0 or not gsl_sbh_i.bar.needed then
      give gsl_sbh_none
    end
    if not (is_finite_number(x)) or not (is_finite_number(y)) then
      give gsl_sbh_none
    end
    if x < gsl_sbh_i.track_x or x >= gsl_sbh_i.track_x + gsl_sbh_i.track_width then
      give gsl_sbh_none
    end
    if y < gsl_sbh_i.track_y or y >= gsl_sbh_i.track_y + gsl_sbh_i.track_height then
      give gsl_sbh_none
    end
    let gsl_sbh_on_thumb = no
    if y >= gsl_sbh_i.thumb_y and y < gsl_sbh_i.thumb_y + gsl_sbh_i.thumb_height then
      set gsl_sbh_on_thumb to yes
    end
    let gsl_sbh_region = "track"
    if gsl_sbh_on_thumb then
      set gsl_sbh_region to "thumb"
    end
    give {hit: yes, region: gsl_sbh_region, on_thumb: gsl_sbh_on_thumb, on_track: not gsl_sbh_on_thumb, x: x, y: y, scroll_top: gsl_sbh_i.state.scroll_top, max_scroll: gsl_sbh_i.max_scroll, track: {x: gsl_sbh_i.track_x, y: gsl_sbh_i.track_y, width: gsl_sbh_i.track_width, height: gsl_sbh_i.track_height}, thumb: {x: gsl_sbh_i.thumb_x, y: gsl_sbh_i.thumb_y, width: gsl_sbh_i.thumb_width, height: gsl_sbh_i.thumb_height}}
  end

  to scrollbar_hit(state, x, y)
    give scrollbar_hit_in_layout(state, x, y, {})
  end

  to thumb_drag_to_scroll(state, pointer_y, grab_offset, layout)
    let gsl_td_i = scrollbar_frame_info(state, layout)
    let gsl_td_s = gsl_td_i.state
    if not (is_finite_number(pointer_y)) or not (is_finite_number(grab_offset)) then
      give gsl_td_s
    end
    if gsl_td_i.sb_width <= 0 or not gsl_td_i.bar.needed then
      give gsl_td_s
    end
    if gsl_td_i.track_height <= 0 or gsl_td_i.thumb_travel <= 0 then
      give gsl_td_s
    end
    if gsl_td_i.max_scroll <= 0 then
      give scroll_to(gsl_td_s, 0)
    end
    // Bound each operand before subtracting so finite-extreme pointer events
    // (for example 1.797e308 and -1.797e308) cannot overflow to infinity and
    // trap the UI. The clamped range is far wider than any valid track.
    let gsl_td_bound = max_coord_value() * 4
    let gsl_td_pointer = pointer_y
    if gsl_td_pointer > gsl_td_bound then
      set gsl_td_pointer to gsl_td_bound
    end
    if gsl_td_pointer < 0 - gsl_td_bound then
      set gsl_td_pointer to 0 - gsl_td_bound
    end
    let gsl_td_grab = grab_offset
    if gsl_td_grab > gsl_td_bound then
      set gsl_td_grab to gsl_td_bound
    end
    if gsl_td_grab < 0 - gsl_td_bound then
      set gsl_td_grab to 0 - gsl_td_bound
    end
    let gsl_td_top = gsl_td_pointer - gsl_td_grab
    let gsl_td_min = gsl_td_i.track_y
    let gsl_td_max = gsl_td_i.track_y + gsl_td_i.thumb_travel
    if gsl_td_top < gsl_td_min then
      set gsl_td_top to gsl_td_min
    end
    if gsl_td_top > gsl_td_max then
      set gsl_td_top to gsl_td_max
    end
    let gsl_td_delta = gsl_td_top - gsl_td_i.track_y
    let gsl_td_target = floor((gsl_td_delta * gsl_td_i.max_scroll) / gsl_td_i.thumb_travel)
    if gsl_td_target < 0 then
      set gsl_td_target to 0
    end
    if gsl_td_target > gsl_td_i.max_scroll then
      set gsl_td_target to gsl_td_i.max_scroll
    end
    give scroll_to(gsl_td_s, gsl_td_target)
  end

  to thumb_drag_to_scroll_at(state, pointer_y, layout)
    give thumb_drag_to_scroll(state, pointer_y, 0, layout)
  end

  to index_at_xy_in_layout(state, x, y, layout)
    let gsl_xy_s = clamp_state(state)
    let gsl_xy_lay = sanitize_layout(layout)
    let gsl_xy_geo = compute_frame_geometry(gsl_xy_s, gsl_xy_lay)
    if gsl_xy_s.total == 0 or gsl_xy_s.height == 0 then
      give nothing
    end
    if gsl_xy_geo.width <= 0 or gsl_xy_geo.height <= 0 or gsl_xy_geo.row_height <= 0 then
      give nothing
    end
    if not (is_finite_number(x)) or not (is_finite_number(y)) then
      give nothing
    end
    let gsl_xy_local_x = x - gsl_xy_lay.x
    if gsl_xy_local_x < 0 or gsl_xy_local_x >= gsl_xy_geo.width then
      give nothing
    end
    let gsl_xy_info = scrollbar_frame_info(gsl_xy_s, layout)
    if gsl_xy_info.row_width <= 0 or gsl_xy_local_x >= gsl_xy_info.row_width then
      give nothing
    end
    let gsl_xy_limit_h = rendered_rows_extent(gsl_xy_s, gsl_xy_geo)
    let gsl_xy_local_y = y - gsl_xy_lay.y
    if gsl_xy_local_y < 0 or gsl_xy_local_y >= gsl_xy_limit_h then
      give nothing
    end
    let gsl_xy_row = floor(gsl_xy_local_y / gsl_xy_geo.row_height)
    if gsl_xy_row < 0 then
      give nothing
    end
    let gsl_xy_window = visible_range(gsl_xy_s)
    if gsl_xy_row >= gsl_xy_window.count then
      give nothing
    end
    let gsl_xy_idx = gsl_xy_s.scroll_top + gsl_xy_row
    if gsl_xy_idx < 0 or gsl_xy_idx >= gsl_xy_s.total then
      give nothing
    end
    give gsl_xy_idx
  end

  to index_at_xy(state, x, y)
    give index_at_xy_in_layout(state, x, y, {})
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
    let gsl_61_available = 0
    if use_items then
      if is_list(items) then
        set gsl_61_available to length of items
      end
    end
    let gsl_61_marker_count = cell_width_of_clean_text(gsl_61_lay.marker)
    let gsl_61_budget = frame_row_char_budget(gsl_61_s.height)
    let gsl_61_budget_remaining = max_frame_text_chars_value()
    let gsl_61_limit = label_char_limit(gsl_61_text_w - gsl_61_marker_count)
    if gsl_61_limit > gsl_61_budget then
      set gsl_61_limit to gsl_61_budget
    end
    let gsl_61_cache_valid = no
    let gsl_61_cache_key_text = ""
    let gsl_61_cache_key_len = -1
    let gsl_61_cache_key_cap = -1
    let gsl_61_cache_limit = -1
    let gsl_61_cache_row_budget = -1
    let gsl_61_cache_truncated = no
    let gsl_61_cache_text = ""
    let gsl_61_content_w = gsl_61_text_w - gsl_61_marker_count
    let gsl_61_row_cache_valid = no
    let gsl_61_row_cache_text = ""
    let gsl_61_callable = type_of(label_fn) == "function"
    // Render only the visible window. Overscan is a data/range concept and must
    // not invoke user callbacks or sanitize rows that cannot be drawn.
    let gsl_61_i = gsl_61_window.start
    while gsl_61_i < gsl_61_window.stop
      let gsl_61_row_budget = gsl_61_budget
      if gsl_61_budget_remaining < gsl_61_row_budget then
        set gsl_61_row_budget to gsl_61_budget_remaining
      end
      let gsl_61_input_budget = frame_row_input_budget(gsl_61_row_budget)
      let gsl_61_clean_label = ""
      let gsl_61_use_row_cache = no
      let gsl_61_cached_row = ""
      let gsl_61_refresh_row_cache = no
      let gsl_61_selected_row = no
      if is_number(gsl_61_s.selected) then
        if gsl_61_s.selected == gsl_61_i then
          set gsl_61_selected_row to yes
        end
      end
      if gsl_61_text_w > 0 and gsl_61_row_budget > 0 then
        if use_items then
          if gsl_61_i < gsl_61_available then
            let gsl_61_raw = items[gsl_61_i]
            let gsl_61_key_cap = row_cache_key_cap(gsl_61_row_budget, gsl_61_limit, gsl_61_input_budget)
            let gsl_61_ident = row_cache_identity(gsl_61_raw, gsl_61_key_cap)
            let gsl_61_cacheable = gsl_61_ident.usable
            let gsl_61_key_len = gsl_61_ident.key_len
            let gsl_61_key_text = gsl_61_ident.key_text
            let gsl_61_truncated = gsl_61_ident.truncated
            let gsl_61_cache_match = no
            if gsl_61_cacheable and gsl_61_cache_valid and gsl_61_cache_limit == gsl_61_limit and gsl_61_cache_row_budget == gsl_61_row_budget and gsl_61_cache_key_cap == gsl_61_key_cap and gsl_61_cache_key_len == gsl_61_key_len and gsl_61_cache_truncated == gsl_61_truncated and gsl_61_cache_key_text == gsl_61_key_text then
              set gsl_61_cache_match to yes
            end
            if gsl_61_cache_match then
              set gsl_61_clean_label to gsl_61_cache_text
              if not gsl_61_selected_row and gsl_61_row_cache_valid then
                set gsl_61_use_row_cache to yes
                set gsl_61_cached_row to gsl_61_row_cache_text
              end
            else
              let gsl_61_res = sanitize_row_value_budgeted(gsl_61_raw, gsl_61_content_w, gsl_61_limit, gsl_61_input_budget)
              set gsl_61_clean_label to gsl_61_res.text
              if gsl_61_cacheable then
                set gsl_61_cache_valid to yes
                set gsl_61_cache_key_text to gsl_61_key_text
                set gsl_61_cache_key_len to gsl_61_key_len
                set gsl_61_cache_key_cap to gsl_61_key_cap
                set gsl_61_cache_limit to gsl_61_limit
                set gsl_61_cache_row_budget to gsl_61_row_budget
                set gsl_61_cache_truncated to gsl_61_truncated
                set gsl_61_cache_text to gsl_61_clean_label
                set gsl_61_refresh_row_cache to yes
              else
                set gsl_61_cache_valid to no
                set gsl_61_row_cache_valid to no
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
              let gsl_61_key_cap = row_cache_key_cap(gsl_61_row_budget, gsl_61_limit, gsl_61_input_budget)
              let gsl_61_ident = row_cache_identity(gsl_61_out, gsl_61_key_cap)
              let gsl_61_cacheable = gsl_61_ident.usable
              let gsl_61_key_len = gsl_61_ident.key_len
              let gsl_61_key_text = gsl_61_ident.key_text
              let gsl_61_truncated = gsl_61_ident.truncated
              let gsl_61_cache_match = no
              if gsl_61_cacheable and gsl_61_cache_valid and gsl_61_cache_limit == gsl_61_limit and gsl_61_cache_row_budget == gsl_61_row_budget and gsl_61_cache_key_cap == gsl_61_key_cap and gsl_61_cache_key_len == gsl_61_key_len and gsl_61_cache_truncated == gsl_61_truncated and gsl_61_cache_key_text == gsl_61_key_text then
                set gsl_61_cache_match to yes
              end
              if gsl_61_cache_match then
                set gsl_61_clean_label to gsl_61_cache_text
                if not gsl_61_selected_row and gsl_61_row_cache_valid then
                  set gsl_61_use_row_cache to yes
                  set gsl_61_cached_row to gsl_61_row_cache_text
                end
              else
                let gsl_61_res = sanitize_row_output_budgeted(gsl_61_out, gsl_61_content_w, gsl_61_limit, gsl_61_input_budget)
                set gsl_61_clean_label to gsl_61_res.text
                if gsl_61_cacheable then
                  set gsl_61_cache_valid to yes
                  set gsl_61_cache_key_text to gsl_61_key_text
                  set gsl_61_cache_key_len to gsl_61_key_len
                  set gsl_61_cache_key_cap to gsl_61_key_cap
                  set gsl_61_cache_limit to gsl_61_limit
                  set gsl_61_cache_row_budget to gsl_61_row_budget
                  set gsl_61_cache_truncated to gsl_61_truncated
                  set gsl_61_cache_text to gsl_61_clean_label
                  set gsl_61_refresh_row_cache to yes
                else
                  set gsl_61_cache_valid to no
                  set gsl_61_row_cache_valid to no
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
        // Extend the final full-window row to the frame bottom so the
        // framebuffer has no uncovered gap after pixel-cap rounding. Hit
        // testing still uses rendered_rows_extent so pixel-cap slack below
        // the logical rows remains non-interactive.
        if gsl_61_rel == gsl_61_s.height - 1 and gsl_61_window.count == gsl_61_s.height then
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
          let gsl_61_row_text = ""
          if gsl_61_use_row_cache then
            set gsl_61_row_text to gsl_61_cached_row
          else
            let gsl_61_row = tui_row_budgeted(gsl_61_i, gsl_61_clean_label, gsl_61_s.selected, gsl_61_text_w, gsl_61_lay.marker, gsl_61_marker_count, gsl_61_row_budget)
            set gsl_61_row_text to gsl_61_row.text
            if gsl_61_refresh_row_cache then
              if gsl_61_selected_row then
                set gsl_61_row_cache_valid to no
              else
                set gsl_61_row_cache_valid to yes
                set gsl_61_row_cache_text to gsl_61_row_text
              end
            end
          end
          if length of gsl_61_row_text > 0 then
            set gsl_61_budget_remaining to gsl_61_budget_remaining - length of gsl_61_row_text
            if gsl_61_budget_remaining < 0 then
              set gsl_61_budget_remaining to 0
            end
            set gsl_61_commands to push(gsl_61_commands, {op: "draw_text", x: gsl_61_lay.x + gsl_61_lay.padding, y: gsl_61_py, width: gsl_61_text_w, height: gsl_61_ph, text: gsl_61_row_text, color: gsl_61_text_color})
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

  to render_rbos_fb(items, state, layout)
    give build_frame("rbos-fb", state, layout, items, yes, noop_label)
  end

  to render_rbos_fb_virtual(state, layout, label_fn)
    give build_frame("rbos-fb", state, layout, [], no, label_fn)
  end

  to render_wasm(items, state, layout)
    give build_frame("wasm", state, layout, items, yes, noop_label)
  end

  to render_wasm_virtual(state, layout, label_fn)
    give build_frame("wasm", state, layout, [], no, label_fn)
  end

  to fb_frame(items, state, layout)
    give render_rbos_fb(items, state, layout)
  end

  to wasm_frame(items, state, layout)
    give render_wasm(items, state, layout)
  end
end
