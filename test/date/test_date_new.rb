# frozen_string_literal: true
require 'test/unit'
require 'date'

class TestDateNew < Test::Unit::TestCase

  def test_ordinal_and_calendar_start_paths
    assert_equal(Date.new(2001, 3, 1), Date.ordinal(2001, 60))
    assert_equal(2, Date.new(2001, 2, 3, Date::JULIAN).month)
    assert_equal(2, Date.new(2001, 2, 3, Date::GREGORIAN).month)
    assert_equal(2086308, Date.new(1000, 1, 1).jd)  # before the reform -> Julian
  end

  def test_datetime_new_offset_type_errors
    assert_raise(TypeError) { DateTime.new(2001, 1, 1, 0, 0, 0, Object.new) }
    assert_raise(TypeError) { DateTime.new(nil) }
  end

  def test_valid_and_leap_predicates_true
    # Happy paths for the predicate class methods.
    assert_equal(true, Date.valid_civil?(2001, 2, 3))
    assert_equal(true, Date.valid_ordinal?(2001, 60))
    assert_equal(true, Date.gregorian_leap?(2000))
    assert_equal(true, Date.julian_leap?(1900))
    assert_equal(true, Date.leap?(2000))
  end

  def test_jd
    d = Date.jd
    dt = DateTime.jd
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])
    assert_equal([-4712, 1, 1], [dt.year, dt.mon, dt.mday])
    assert_equal([0, 0, 0], [dt.hour, dt.min, dt.sec])

    d2 = Date.jd
    dt2 = DateTime.jd
    assert_equal(d, d2)
    assert_equal(dt, dt2)

    d = Date.jd(0)
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])
    d = DateTime.jd(0, 0,0,0, 0)
    assert_equal([-4712, 1, 1, 0, 0, 0, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
    d = DateTime.jd(0, 0,0,0, '+0900')
    assert_equal([-4712, 1, 1, 0, 0, 0, 9.to_r/24],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
  end

  def test_jd__ex
    assert_raise(Date::Error) do
      DateTime.jd(0, 23,59,60,0)
    end
  end

  def test_valid_with_invalid_types
    o = Object.new
    assert_equal(false, Date.valid_jd?(o))
    assert_equal(false, Date.valid_civil?(o, 1, 1))
    assert_equal(false, Date.valid_civil?(1, o, 1))
    assert_equal(false, Date.valid_civil?(1, 1, o))
    assert_equal(false, Date.valid_ordinal?(o, 1))
    assert_equal(false, Date.valid_ordinal?(1, o))
    assert_equal(false, Date.valid_commercial?(o, 1, 1))
    assert_equal(false, Date.valid_commercial?(1, o, 1))
    assert_equal(false, Date.valid_commercial?(1, 1, o))
  end

  def test_invalid_types
    o = Object.new
    assert_raise(TypeError) { Date.julian_leap?(o) }
    assert_raise(TypeError) { Date.gregorian_leap?(o) }
    assert_raise(TypeError) { Date.jd(o) }
    assert_raise(TypeError) { Date.new(o) }
    assert_raise(TypeError) { Date.new(1, o) }
    assert_raise(TypeError) { Date.new(1, 1, o) }
    assert_raise(TypeError) { Date.ordinal(o) }
    assert_raise(TypeError) { Date.ordinal(1, o) }
    assert_raise(TypeError) { Date.commercial(o) }
    assert_raise(TypeError) { Date.commercial(1, o) }
    assert_raise(TypeError) { Date.commercial(1, 1, o) }

    assert_raise(TypeError) { DateTime.jd(o) }
    assert_raise(TypeError) { DateTime.jd(1, o) }
    assert_raise(TypeError) { DateTime.jd(1, 1, o) }
    assert_raise(TypeError) { DateTime.jd(1, 1, 1, o) }
    assert_raise(TypeError) { DateTime.new(o) }
    assert_raise(TypeError) { DateTime.new(1, o) }
    assert_raise(TypeError) { DateTime.new(1, 1, o) }
    assert_raise(TypeError) { DateTime.new(1, 1, 1, o) }
    assert_raise(TypeError) { DateTime.new(1, 1, 1, 1, o) }
    assert_raise(TypeError) { DateTime.new(1, 1, 1, 1, 1, o) }
    assert_raise(TypeError) { DateTime.ordinal(o) }
    assert_raise(TypeError) { DateTime.ordinal(1, o) }
    assert_raise(TypeError) { DateTime.ordinal(1, 1, o) }
    assert_raise(TypeError) { DateTime.ordinal(1, 1, 1, o) }
    assert_raise(TypeError) { DateTime.ordinal(1, 1, 1, 1, o) }
    assert_raise(TypeError) { DateTime.commercial(o) }
    assert_raise(TypeError) { DateTime.commercial(1, o) }
    assert_raise(TypeError) { DateTime.commercial(1, 1, o) }
    assert_raise(TypeError) { DateTime.commercial(1, 1, 1, o) }
    assert_raise(TypeError) { DateTime.commercial(1, 1, 1, 1, o) }
    assert_raise(TypeError) { DateTime.commercial(1, 1, 1, 1, 1, o) }
  end

  def test_ordinal
    d = Date.ordinal
    dt = DateTime.ordinal
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])
    assert_equal([-4712, 1, 1], [dt.year, dt.mon, dt.mday])
    assert_equal([0, 0, 0], [dt.hour, dt.min, dt.sec])

    d2 = Date.ordinal
    dt2 = DateTime.ordinal
    assert_equal(d, d2)
    assert_equal(dt, dt2)

    d = Date.ordinal(-4712,1)
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])

    d = Date.ordinal(-4712,1.0)
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])

    d = DateTime.ordinal(-4712,1, 0,0,0, 0)
    assert_equal([-4712, 1, 1, 0, 0, 0, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
    d = DateTime.ordinal(-4712,1, 0,0,0, '+0900')
    assert_equal([-4712, 1, 1, 0, 0, 0, 9.to_r/24],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
  end

  def test_ordinal__neg
    d = Date.ordinal(-1,-1)
    assert_equal([-1, 365], [d.year, d.yday])

    d = DateTime.ordinal(-1,-1, -1,-1,-1, 0)
    assert_equal([-1, 365, 23, 59, 59, 0],
		 [d.year, d.yday, d.hour, d.min, d.sec, d.offset])
  end

  def test_ordinal__ex
    assert_raise(Date::Error) do
      Date.ordinal(2001,366)
    end
    assert_raise(Date::Error) do
      DateTime.ordinal(2001,365, 23,59,60, 0)
    end
  end

  def test_civil
    d = Date.civil
    dt = DateTime.civil
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])
    assert_equal([-4712, 1, 1], [dt.year, dt.mon, dt.mday])
    assert_equal([0, 0, 0], [dt.hour, dt.min, dt.sec])

    d2 = Date.civil
    dt2 = DateTime.civil
    assert_equal(d, d2)
    assert_equal(dt, dt2)

    d = Date.civil(-4712,1,1)
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])

    d = Date.civil(-4712,1,1.0)
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])

    d = DateTime.civil(-4712,1,1, 0,0,0, 0)
    assert_equal([-4712, 1, 1, 0, 0, 0, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
    d = DateTime.civil(-4712,1,1, 0,0,0, '+0900')
    assert_equal([-4712, 1, 1, 0, 0, 0, 9.to_r/24],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])


    d = DateTime.civil(2001,2,3 + 1.to_r/2)
    assert_equal([2001, 2, 3, 12, 0, 0, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
    d = DateTime.civil(2001,2,3, 4 + 1.to_r/2)
    assert_equal([2001, 2, 3, 4, 30, 0, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
    d = DateTime.civil(2001,2,3, 4,5 + 1.to_r/2)
    assert_equal([2001, 2, 3, 4, 5, 30, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
    d = DateTime.civil(2001,2,3, 4,5,6 + 1.to_r/2)
    assert_equal([2001, 2, 3, 4, 5, 6, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
    assert_equal(1.to_r/2, d.sec_fraction)

    d = DateTime.civil(2001, 2)
    assert_equal([2001, 2, 1, 0, 0, 0, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
  end

  def test_civil_float_arg_rounds_to_nanosecond
    # Oracle (C ext): a Float argument is taken to nanosecond precision, so the
    # second fraction is an exact decimal rather than a binary approximation.
    assert_equal(Rational(7, 10), DateTime.new(2001,2,3,4,5,6.7).sec_fraction)
    assert_equal(Rational(1, 10), DateTime.new(2001,2,3,4,5,6.1).sec_fraction)
    assert_equal(Rational(123456789, 1000000000),
		 DateTime.new(2001,2,3,4,5,6.123456789).sec_fraction)
    # Rounds to the nearest nanosecond (carrying into the whole second).
    assert_equal([7, Rational(0, 1)],
		 [DateTime.new(2001,2,3,4,5,6.9999999999).sec,
		  DateTime.new(2001,2,3,4,5,6.9999999999).sec_fraction])
    # A fractional Float hour/minute/day also rounds to nanosecond.
    assert_equal(Rational(0, 1), DateTime.new(2001,2,3,4.7).sec_fraction)
    assert_equal(Rational(1, 10), DateTime.new(2001,2,3.0000011574074074).sec_fraction)
    # A Rational argument stays exact (not rounded).
    assert_equal(Rational(2, 3), DateTime.new(2001,2,3,4,5,Rational(20,3)).sec_fraction)
  end

  def test_civil_float_rounding_carries_into_minute
    # Oracle (C ext): when the nanosecond-rounded sub-second reaches a whole
    # second it must carry into the minute (and hour), not raise.
    assert_equal('2001-02-03T01:42:00+00:00', DateTime.new(2001,2,3,1.7).to_s)
    assert_equal('2001-02-03T04:06:00+00:00', DateTime.new(2001,2,3,4,5,59.9999999999).to_s)
    # No spurious carry when the rounded fraction stays below a second.
    assert_equal('2001-02-03T04:59:59+00:00', DateTime.new(2001,2,3,4,59.9999999999).to_s)
    assert_equal('2001-02-03T23:59:59+00:00', DateTime.new(2001,2,3,23.9999999999).to_s)
    assert_equal('2001-02-03T23:59:59+00:00', DateTime.new(2001,2,3.9999999999).to_s)
    # A fractional-hour Float must never raise across the whole day.
    (0..239).each do |i|
      assert_nothing_raised("hour=#{i * 0.1}") { DateTime.new(2001,2,3, i * 0.1) }
    end
  end

  def test_jd_ordinal_commercial_float_rounds_to_nanosecond
    # Oracle (C ext): the fractional-time Float is taken to nanosecond
    # precision in these constructors too, not truncated.
    assert_equal('2001-02-03T04:18:00+00:00', DateTime.jd(2451944, 4.3).to_s)
    assert_equal('2001-02-03T04:18:00+00:00', DateTime.ordinal(2001, 34, 4.3).to_s)
    assert_equal('2001-02-03T04:18:00+00:00', DateTime.commercial(2001, 5, 6, 4.3).to_s)
    # No spurious carry when the rounded fraction stays below a second.
    assert_equal('2001-02-03T23:59:59+00:00', DateTime.jd(2451944, 23.9999999999).to_s)
  end

  def test_civil_fractional_hour_past_24_carries_to_next_day
    # Oracle (C ext): an hour in [24, 25) whose minute/second come from the
    # fraction (not given explicitly) carries one day; >= 25 is invalid.
    assert_equal('2001-02-04T00:30:00+00:00', DateTime.new(2001,2,3,24.5).to_s)
    assert_equal('2001-02-04T00:11:24+00:00', DateTime.new(2001,2,3,24.19).to_s)
    assert_equal('2001-02-04T00:59:59+00:00', DateTime.new(2001,2,3,24.9999999999).to_s)
    assert_equal('2001-02-04T00:00:00+00:00', DateTime.new(2001,2,3,24.0).to_s)
    assert_equal('2001-02-04T00:30:00+00:00', DateTime.new(2001,2,3,Rational(49,2)).to_s)
    assert_raise(Date::Error) { DateTime.new(2001,2,3,25.0) }
    assert_raise(Date::Error) { DateTime.new(2001,2,3,48.5) }
    # An explicitly given minute/second keeps the strict 24:00:00 rule.
    assert_raise(Date::Error) { DateTime.new(2001,2,3,24,30) }
    assert_equal('2001-02-04T00:00:00+00:00', DateTime.new(2001,2,3,24,0,0).to_s)
    # The same carry applies to jd/ordinal/commercial.
    assert_equal('2001-02-04T00:30:00+00:00', DateTime.jd(2451944, 24.5).to_s)
    assert_equal('2001-02-04T00:30:00+00:00', DateTime.ordinal(2001, 34, 24.5).to_s)
    assert_equal('2001-02-04T00:30:00+00:00', DateTime.commercial(2001, 5, 6, 24.5).to_s)
  end

  def test_negative_time_out_of_range_raises
    # Oracle (C ext valid_time_p): a negative field is brought into range by
    # adding one period once; if it is still negative, it is invalid.
    # The boundary -60/-24 is valid (becomes 0), -61/-1000 is not.
    assert_equal('2001-02-03T00:00:00+00:00', DateTime.new(2001,2,3,0,-60,0).to_s)
    assert_equal('2001-02-03T00:00:00+00:00', DateTime.new(2001,2,3,0,0,-60).to_s)
    assert_equal('2001-02-03T00:59:00+00:00', DateTime.new(2001,2,3,0,-1,0).to_s)
    assert_equal('2001-02-03T00:00:59+00:00', DateTime.new(2001,2,3,0,0,-1).to_s)

    assert_raise(Date::Error) { DateTime.new(2001,2,3,0,-61,0) }
    assert_raise(Date::Error) { DateTime.new(2001,2,3,0,-1000,0) }
    assert_raise(Date::Error) { DateTime.new(2001,2,3,0,0,-61) }
    assert_raise(Date::Error) { DateTime.new(2001,2,3,0,0,-1000) }

    # The same rule applies to jd/ordinal/commercial.
    assert_equal('2001-02-03T00:59:00+00:00', DateTime.jd(2451944,0,-1,0).to_s)
    assert_raise(Date::Error) { DateTime.jd(2451944,0,0,-61) }
    assert_raise(Date::Error) { DateTime.jd(2451944,0,-61,0) }
    assert_raise(Date::Error) { DateTime.ordinal(2001,34,0,0,-61) }
    assert_raise(Date::Error) { DateTime.commercial(2001,5,6,0,-61,0) }
  end

  def test_negative_hour_with_rounding_carry
    # Oracle (C ext): a negative hour/minute is normalized to its real value
    # BEFORE a rounded-up sub-second carries; the carry must propagate from
    # the normalized field (e.g. -1h -> 23h), not from the raw negative one.
    assert_equal('2001-02-04T00:00:00+00:00',
                 DateTime.new(2001,2,3,-1,59,59.9999999999).to_s)
    assert_equal('2001-02-03T01:00:00+00:00',
                 DateTime.new(2001,2,3,0,-1,59.9999999999).to_s)
    # Without the rounding carry the negative fields just normalize in place.
    assert_equal('2001-02-03T23:59:59+00:00',
                 DateTime.new(2001,2,3,-1,59,59).to_s)
  end

  def test_civil__neg
    d = Date.civil(-1,-1,-1)
    assert_equal([-1, 12, 31], [d.year, d.mon, d.mday])

    d = DateTime.civil(-1,-1,-1, -1,-1,-1, 0)
    assert_equal([-1, 12, 31, 23, 59, 59, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
  end

  def test_civil__ex
    assert_raise(Date::Error) do
      Date.civil(2001,2,29)
    end
    assert_raise(Date::Error) do
      DateTime.civil(2001,2,28, 23,59,60, 0)
    end
    assert_raise(Date::Error) do
      DateTime.civil(2001,2,28, 24,59,59, 0)
    end
  end

  def test_civil__offset
    d = DateTime.civil(2001,2,3, 0,0,0, Rational(1, 1))
    assert_equal(1.to_r, d.offset)
    d = DateTime.civil(2001,2,3, 0,0,0, Rational(-1, 1))
    assert_equal(-1.to_r, d.offset)

    # An out-of-range offset is ignored, as it is for the equivalent Integer.
    assert_warning(/invalid offset/) do
      d = DateTime.civil(2001,2,3, 0,0,0, 2)
    end
    assert_equal(0, d.offset)
    assert_warning(/invalid offset/) do
      d = DateTime.civil(2001,2,3, 0,0,0, Rational(2, 1))
    end
    assert_equal(0, d.offset)
    assert_warning(/invalid offset/) do
      d = DateTime.civil(2001,2,3, 0,0,0, Rational(49710, 1))
    end
    assert_equal(0, d.offset)
  end

  def test_civil__string_offset_range
    day = ->(z) { DateTime.new(2001, 2, 3, 0, 0, 0, z).offset }
    # Valid forms.
    assert_equal(Rational(1439, 1440), day['+2359'])
    assert_equal(Rational(1439, 1440), day['+23:59'])
    assert_equal(Rational(86399, 86400), day['+23:59:59'])
    # A bare hour is not multi-field, so +24 (exactly one day) is still valid.
    assert_equal(Rational(1, 1), day['+24'])
    # Compact multi-field forms (3+ digits) are range-checked like the C
    # extension; an out-of-range field is ignored (offset 0).
    assert_equal(0, day['+2400'])
    assert_equal(0, day['+2430'])
    assert_equal(0, day['+2360'])
    assert_equal(0, day['+0060'])
    assert_equal(0, day['+9900'])
    assert_equal(0, day['+960'])
    assert_equal(0, day['+240000'])
    assert_equal(0, day['+00:60'])
    assert_equal(0, day['+24:00'])
    assert_equal(0, day['utc+2400'])
    # A bare hour beyond one day exceeds the +/- one day limit and is ignored.
    assert_warning(/invalid offset is ignored/) do
      assert_equal(0, day['+25'])
    end
    assert_warning(/invalid offset is ignored/) do
      assert_equal(0, day['+99'])
    end
    assert_warning(/invalid offset is ignored/) do
      assert_equal(0, day['-99'])
    end
    # A decimal-hour offset (deprecated in the C extension) is not supported
    # here; it is ignored, so the offset is 0. See ruby/date#155.
    assert_equal(0, day['+9.5'])
    assert_equal(0, day['+23,5'])
  end

  def test_new_offset_string_range
    base = DateTime.new(2001, 2, 3, 12, 0, 0, 0)
    assert_equal(Rational(1439, 1440), base.new_offset('+23:59').offset)
    assert_equal(0, base.new_offset('+2400').offset)
    assert_equal(0, base.new_offset('+9900').offset)
    assert_warning(/invalid offset is ignored/) do
      assert_equal(0, base.new_offset('+99').offset)
    end
  end

  def test_civil__reform
    d = Date.jd(Date::ENGLAND, Date::ENGLAND)
    dt = DateTime.jd(Date::ENGLAND, 0,0,0,0, Date::ENGLAND)
    assert_equal([1752, 9, 14], [d.year, d.mon, d.mday])
    assert_equal([1752, 9, 14], [dt.year, dt.mon, dt.mday])
    d -= 1
    dt -= 1
    assert_equal([1752, 9, 2], [d.year, d.mon, d.mday])
    assert_equal([1752, 9, 2], [dt.year, dt.mon, dt.mday])

    d = Date.jd(Date::ITALY, Date::ITALY)
    dt = DateTime.jd(Date::ITALY, 0,0,0,0, Date::ITALY)
    assert_equal([1582, 10, 15], [d.year, d.mon, d.mday])
    assert_equal([1582, 10, 15], [dt.year, dt.mon, dt.mday])
    d -= 1
    dt -= 1
    assert_equal([1582, 10, 4], [d.year, d.mon, d.mday])
    assert_equal([1582, 10, 4], [dt.year, dt.mon, dt.mday])

    d = Date.civil(1582,10,-17)
    assert_equal([1582, 10, 15], [d.year, d.mon, d.mday])
    d = Date.civil(1582,10,-18)
    assert_equal([1582, 10, 4], [d.year, d.mon, d.mday])
    d = DateTime.civil(1582,10,-21)
    assert_equal([1582, 10, 1], [d.year, d.mon, d.mday])
    assert_equal(false, Date.valid_civil?(1582,10,-22))
  end

  def test_civil__reform_negative_mday_custom_cutover
    # A custom Gregorian cutover whose reform gap falls near the end of the
    # month: the last existing day of the month must be found by scanning down
    # (as the C extension's c_find_ldom does), not by taking the next month's
    # first day minus one. sg = 1900-02-05 (Gregorian) leaves 1900-01-23 as the
    # last day of January 1900.
    sg = Date.new(1900, 2, 5, Date::GREGORIAN).jd
    assert_equal([1900, 1, 23], Date.new(1900, 1, -1, sg).then { |d| [d.year, d.mon, d.mday] })
    assert_equal([1900, 1, 10], Date.new(1900, 1, -14, sg).then { |d| [d.year, d.mon, d.mday] })
    assert_equal(true, Date.valid_civil?(1900, 1, -1, sg))
  end

  def test_invalid_start
    d = nil
    assert_warning(/invalid start/) do
      d = Date.jd(0, 0)
    end
    assert_equal([-4712, 1, 1, Date::ITALY],
		 [d.year, d.mon, d.mday, d.start])
    assert_warning(/invalid start/) do
      d = Date.civil(2001,2,3, 3000000)
    end
    assert_equal([2451944, Date::ITALY], [d.jd, d.start])
    assert_warning(/invalid start/) do
      d = Date.civil(2001,2,3).new_start(1)
    end
    assert_equal(Date::ITALY, d.start)
  end

  def test_invalid_start_boundaries
    # The valid range for a finite start matches the C extension:
    # 2298874 (ns 1582-01-01) .. 2426355 (os 1930-12-31), inclusive.
    # Infinities are valid; NaN and any finite value outside the range are
    # ignored (warning + fallback to ITALY).
    assert_warning('') do
      assert_equal(2298874, Date.jd(0, 2298874).start)
      assert_equal(2426355, Date.jd(0, 2426355).start)
      assert_equal(Date::ENGLAND, Date.jd(0, Date::ENGLAND).start)
      assert_equal(Float::INFINITY, Date.jd(0, Date::JULIAN).start)
      assert_equal(-Float::INFINITY, Date.jd(0, Date::GREGORIAN).start)
    end
    assert_warning(/invalid start/) do
      assert_equal(Date::ITALY, Date.jd(0, 2298873).start)
    end
    assert_warning(/invalid start/) do
      assert_equal(Date::ITALY, Date.jd(0, 2426356).start)
    end
    assert_warning(/invalid start/) do
      assert_equal(Date::ITALY, Date.jd(0, Float::NAN).start)
    end
    # new_start shares the same validation.
    assert_warning('') do
      assert_equal(Date::ENGLAND, Date.new(2001,2,3).new_start(Date::ENGLAND).start)
    end
    assert_warning(/invalid start/) do
      assert_equal(Date::ITALY, Date.new(2001,2,3).new_start(0).start)
    end
  end

  def test_non_numeric_start_raises
    # A non-numeric start is a TypeError, not a silent fallback (the C
    # extension's NUM2DBL). This holds across the constructors, new_start, the
    # parse/strptime entry points, and the validity predicates.
    assert_raise(TypeError) { Date.new(2001, 1, 1, nil) }
    assert_raise(TypeError) { Date.jd(1, "x") }
    assert_raise(TypeError) { Date.ordinal(2001, 34, nil) }
    assert_raise(TypeError) { Date.commercial(2001, 5, 3, nil) }
    assert_raise(TypeError) { Date.new(2001, 1, 1).new_start(nil) }
    assert_raise(TypeError) { Date.parse("2001-02-03", true, nil) }
    assert_raise(TypeError) { Date.strptime("2001-02-03", "%F", nil) }
    assert_raise(TypeError) { Date.valid_civil?(2001, 2, 3, nil) }
    assert_raise(TypeError) { Date.valid_ordinal?(2001, 34, nil) }
    assert_raise(TypeError) { Date.valid_commercial?(2001, 5, 3, nil) }
    assert_raise(TypeError) { Date.valid_jd?(1, nil) }
    assert_raise(TypeError) { DateTime.new(2001, 1, 1, 0, 0, 0, 0, nil) }

    # An out-of-range numeric start is still only a warning + fallback, so the
    # predicate holds (clamped to ITALY).
    assert_warning(/invalid start/) do
      assert_equal(true, Date.valid_civil?(2001, 2, 3, 3000000))
    end

    # The NUM2DBL error wording follows the C extension: nil/true/false and the
    # builtin non-numerics report "no implicit conversion of <name> into
    # Float", other objects "can't convert <Class> into Float".
    assert_raise_with_message(TypeError, "no implicit conversion of nil into Float") { Date.new(2001, 1, 1, nil) }
    assert_raise_with_message(TypeError, "no implicit conversion of true into Float") { Date.new(2001, 1, 1, true) }
    assert_raise_with_message(TypeError, "no implicit conversion of false into Float") { Date.new(2001, 1, 1, false) }
    assert_raise_with_message(TypeError, "no implicit conversion of String into Float") { Date.new(2001, 1, 1, "x") }
    assert_raise_with_message(TypeError, "no implicit conversion of Symbol into Float") { Date.new(2001, 1, 1, :x) }
    assert_raise_with_message(TypeError, "can't convert Object into Float") { Date.new(2001, 1, 1, Object.new) }

    # A non-numeric object that defines #to_f is accepted via #to_f, as the C
    # extension does.
    to_f_obj = Object.new
    def to_f_obj.to_f; Date::ITALY.to_f; end
    assert_equal(Date::ITALY, Date.new(2001, 1, 1, to_f_obj).start)
  end

  def test_invalid_start_datetime
    # DateTime shares Date's start validation across all of its constructors:
    # an invalid start is ignored (warning + fallback to ITALY), and the
    # calendar math uses the corrected start.
    assert_warning(/invalid start/) do
      d = DateTime.jd(0, 0, 0, 0, 0, 0)
      assert_equal(Date::ITALY, d.start)
    end
    assert_warning(/invalid start/) do
      # With the raw start the civil fast path would pick the Julian jd; the
      # corrected ITALY start must yield the Gregorian jd 2451944.
      d = DateTime.civil(2001, 2, 3, 0, 0, 0, 0, 3000000)
      assert_equal([2451944, Date::ITALY], [d.jd, d.start])
    end
    assert_warning(/invalid start/) do
      d = DateTime.new(2001, 2, 3).new_start(1)
      assert_equal(Date::ITALY, d.start)
    end
    assert_warning('') do
      assert_equal(Date::ENGLAND, DateTime.jd(0, 0, 0, 0, 0, Date::ENGLAND).start)
      assert_equal(Float::INFINITY, DateTime.jd(0, 0, 0, 0, 0, Date::JULIAN).start)
    end
  end

  def test_commercial
    d = Date.commercial
    dt = DateTime.commercial
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])
    assert_equal([-4712, 1, 1], [dt.year, dt.mon, dt.mday])
    assert_equal([0, 0, 0], [dt.hour, dt.min, dt.sec])

    d2 = Date.commercial
    dt2 = DateTime.commercial
    assert_equal(d, d2)
    assert_equal(dt, dt2)

    d = Date.commercial(1582,40,5)
    assert_equal([1582, 10, 15], [d.year, d.mon, d.mday])

    d = Date.commercial(1582,40,5.0)
    assert_equal([1582, 10, 15], [d.year, d.mon, d.mday])

    d = DateTime.commercial(1582,40,5, 0,0,0, 0)
    assert_equal([1582, 10, 15, 0, 0, 0, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
    d = DateTime.commercial(1582,40,5, 0,0,0, '+0900')
    assert_equal([1582, 10, 15, 0, 0, 0, 9.to_r/24],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
  end

  def test_commercial__neg
    d = Date.commercial(1998,-1,-1)
    assert_equal([1999, 1, 3], [d.year, d.mon, d.mday])

    d = DateTime.commercial(1998,-1,-1, -1,-1,-1, 0)
    assert_equal([1999, 1, 3, 23, 59, 59, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec, d.offset])
  end

  def test_commercial__ex
    assert_raise(Date::Error) do
      Date.commercial(1997,53,1)
    end
    assert_raise(Date::Error) do
      DateTime.commercial(1997,52,1, 23,59,60, 0)
    end
  end

  def test_commercial_p
    assert_equal(false, Date.valid_commercial?(2024, -53, 1))
    assert_equal(false, Date.valid_commercial?(2024, -1227133565, 1))
  end

  def test_weeknum
    d = Date.weeknum
    dt = DateTime.weeknum
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])
    assert_equal([-4712, 1, 1], [dt.year, dt.mon, dt.mday])
    assert_equal([0, 0, 0], [dt.hour, dt.min, dt.sec])

    d = Date.weeknum(2002,11,4, 0)
    assert_equal(2452355, d.jd)

    d = DateTime.weeknum(2002,11,4, 0, 11,22,33)
    assert_equal(2452355, d.jd)
    assert_equal([11,22,33], [d.hour, d.min, d.sec])

    assert_raise(Date::Error) do
      Date.weeknum(1999,53,0, 0)
    end
    assert_raise(Date::Error) do
      Date.weeknum(1999,-53,-1, 0)
    end
  end if Date.respond_to?(:weeknum, true)

  def test_nth_kday
    d = Date.nth_kday
    dt = DateTime.nth_kday
    assert_equal([-4712, 1, 1], [d.year, d.mon, d.mday])
    assert_equal([-4712, 1, 1], [dt.year, dt.mon, dt.mday])
    assert_equal([0, 0, 0], [dt.hour, dt.min, dt.sec])

    d = Date.nth_kday(1992,2, 5,6)
    assert_equal(2448682, d.jd)

    d = DateTime.nth_kday(1992,2, 5,6, 11,22,33)
    assert_equal(2448682, d.jd)
    assert_equal([11,22,33], [d.hour, d.min, d.sec])

    assert_raise(Date::Error) do
      Date.nth_kday(2006,5, 5,0)
    end
    assert_raise(Date::Error) do
      Date.nth_kday(2006,5, -5,0)
    end
  end if Date.respond_to?(:nth_kday, true)

  def test_today
    z = Time.now
    d = Date.today
    t = Time.now
    t2 = Time.utc(t.year, t.mon, t.mday)
    t3 = Time.utc(d.year, d.mon, d.mday)
    assert_in_delta(t2, t3, t - z + 2)

    assert_equal(false, DateTime.respond_to?(:today))
  end

  def test_today_start_does_not_shift_jd
    # Oracle (C ext): the start affects only how the date is displayed, not the
    # underlying instant, so today's Julian Day is the same for any start.
    jd = Date.today.jd
    assert_equal(jd, Date.today(Date::JULIAN).jd)
    assert_equal(jd, Date.today(Date::GREGORIAN).jd)
    assert_equal(jd, Date.today(Date::ENGLAND).jd)
    assert_equal(Date.today, Date.today(Date::JULIAN))
  end

  def test_now_start_does_not_shift_jd
    # Oracle (C ext): like Date.today, the start only affects display, not the
    # instant, so DateTime.now's Julian Day is the same for any start.
    jd = Date.today.jd
    assert_equal(jd, DateTime.now(Date::JULIAN).jd)
    assert_equal(jd, DateTime.now(Date::GREGORIAN).jd)
    assert_equal(jd, DateTime.now(Date::ENGLAND).jd)
  end

  def test_now
    assert_equal(false, Date.respond_to?(:now))

    z = Time.now
    d = DateTime.now
    t = Time.now
    t2 = Time.local(d.year, d.mon, d.mday, d.hour, d.min, d.sec)
    assert_in_delta(t, t2, t - z + 2)
  end

  def test_initialize_frozen
    d = Date.new(2001, 2, 3).freeze
    assert_raise(FrozenError) { d.__send__(:initialize, 1990) }
    assert_equal(Date.new(2001, 2, 3), d)
  end

  def test_memsize
    require 'objspace'
    t = DateTime.now
    size = ObjectSpace.memsize_of(t)
    t.__send__(:initialize_copy, Date.today)
    assert_instance_of(DateTime, t)
    assert_equal(size, ObjectSpace.memsize_of(t), "not reallocated but memsize changed")
  end

  def test_initialize_copy_write_barrier
    omit "no GC.verify_internal_consistency" unless GC.respond_to?(:verify_internal_consistency)
    assert_separately(%w[-rdate], <<~'RUBY')
      big = 10**40
      d = Date.new(2001)
      dt = DateTime.new(2001)
      dt2 = DateTime.new(2001)
      4.times { GC.start }
      d.__send__(:initialize_copy, Date.new(big))
      dt.__send__(:initialize_copy, DateTime.new(big))
      dt2.__send__(:initialize_copy, Date.new(big))
      GC.verify_internal_consistency
      assert_equal(big, d.year)
      assert_equal(big, dt.year)
      assert_equal(big, dt2.year)
    RUBY
  end
end
