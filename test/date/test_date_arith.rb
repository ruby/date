# frozen_string_literal: true
require 'test/unit'
require 'date'

class TestDateArith < Test::Unit::TestCase
  class Rat < Numeric
    def to_r; self; end
  end

  def test__compare_nan
    [Date.new(2000, 1, 1), DateTime.new(2000, 1, 1, 12)].each do |d|
      assert_nil(d <=> Float::NAN)
      assert_equal(false, d == Float::NAN)
    end
  end

  def test_step__incomparable_limit
    d = Date.new(2000, 1, 1)
    [Float::NAN, Object.new].each do |limit|
      no = proc { flunk("yielded for #{limit.inspect}") }
      assert_raise(ArgumentError) { d.upto(limit, &no) }
      assert_raise(ArgumentError) { d.downto(limit, &no) }
      assert_raise(ArgumentError) { d.step(limit, 1, &no) }
      assert_raise(ArgumentError) { d.step(limit, -1, &no) }
    end
  end

  def test__minus_datetime_offset
    # Date - DateTime accounts for the DateTime's offset (absolute instants).
    assert_equal(-11.to_r / 24, Date.new(2001, 2, 3) - DateTime.new(2001, 2, 3, 0, 0, 0, '-11:00'))
  end

  def test_next_month__ex
    e = TypeError
    assert_raise(e) { Date.new(2000, 1, 31) >> nil }
    assert_raise(e) { Date.new(2000, 1, 31) >> '1' }
    assert_raise(e) { DateTime.new(2000, 1, 31) >> nil }
  end

  def test_month_shift_fractional
    # A fractional month count is floored (not truncated toward zero), matching
    # the C extension. << n shifts by floor(-n), so << 1.5 is -2 months.
    d = Date.new(2001, 6, 15)
    assert_equal([2001, 7, 15], (d >> 1.5).then { |x| [x.year, x.mon, x.mday] })
    assert_equal([2001, 4, 15], (d >> -1.5).then { |x| [x.year, x.mon, x.mday] })
    assert_equal([2001, 3, 15], (d >> -2.9).then { |x| [x.year, x.mon, x.mday] })
    assert_equal([2001, 6, 15], (d >> 0.5).then { |x| [x.year, x.mon, x.mday] })
    assert_equal([2001, 7, 15], (d >> Rational(3, 2)).then { |x| [x.year, x.mon, x.mday] })
    e = Date.new(2001, 3, 31)
    assert_equal([2001, 1, 31], (e << 1.5).then { |x| [x.year, x.mon, x.mday] })
    assert_equal([2001, 1, 31], (e << Rational(3, 2)).then { |x| [x.year, x.mon, x.mday] })
  end

  def test_prev_month__ex
    e = TypeError
    assert_raise(e) { Date.new(2000, 1, 31) << nil }
    assert_raise(e) { Date.new(2000, 1, 31) << '1' }
    assert_raise(e) { DateTime.new(2000, 1, 31) << nil }
    # Date#<< rejects a non-numeric up front ("expected numeric"), unlike Date#>>
    # (which lets Integer coercion fail with "... can't be coerced ...").
    assert_raise_with_message(TypeError, "expected numeric") { Date.new(2000, 1, 31) << nil }
    assert_raise_with_message(TypeError, "expected numeric") { Date.new(2000, 1, 31).prev_month(nil) }
    assert_raise_with_message(TypeError, /can't be coerced into Integer/) { Date.new(2000, 1, 31) >> nil }
  end

  def test_step_upto_downto_additional_paths
    # step with a negative integer step (Date fast loop).
    r = []; Date.new(2001, 2, 5).step(Date.new(2001, 2, 1), -2) { |d| r << d.mday }
    assert_equal([5, 3, 1], r)
    # step with a non-integer step takes the general path, both directions.
    r = []; Date.new(2001, 2, 1).step(Date.new(2001, 2, 5), 2r) { |d| r << d.mday }
    assert_equal([1, 3, 5], r)
    r = []; Date.new(2001, 2, 5).step(Date.new(2001, 2, 1), -2r) { |d| r << d.mday }
    assert_equal([5, 3, 1], r)
    # a zero step is rejected on the general path too.
    assert_raise(ArgumentError) { Date.new(2001, 2, 1).step(Date.new(2001, 2, 3), 0r) { } }
    # upto/downto general path (non-Date receiver delegates to step).
    r = []; DateTime.new(2001, 2, 1).upto(DateTime.new(2001, 2, 3)) { |d| r << d.mday }
    assert_equal([1, 2, 3], r)
    r = []; DateTime.new(2001, 2, 3).downto(DateTime.new(2001, 2, 1)) { |d| r << d.mday }
    assert_equal([3, 2, 1], r)
  end

  def test_new_offset
    d = DateTime.new(2002, 3, 14)
    assert_equal(Rational(9, 24), d.new_offset(Rational(9, 24)).offset)
    assert_equal(Rational(9, 24), d.new_offset('+0900').offset)
    n = Rat.new
    assert_raise(TypeError) do
      Timeout.timeout(1) {d.new_offset(n)}
    end
  end

  def test__plus
    d = Date.new(2000,2,29) + -1
    assert_equal([2000, 2, 28], [d.year, d.mon, d.mday])
    d = Date.new(2000,2,29) + 0
    assert_equal([2000, 2, 29], [d.year, d.mon, d.mday])
    d = Date.new(2000,2,29) + 1
    assert_equal([2000, 3, 1], [d.year, d.mon, d.mday])

    d = DateTime.new(2000,2,29) + 1.to_r/2
    assert_equal([2000, 2, 29, 12, 0, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec])
  end

  def test_fractional_day_deprecated
    pat = /Date with fractional day is deprecated/
    d = Date.new(2001, 2, 3)

    [
      -> { Date.new(2001, 2, 3.5) },
      -> { Date.civil(2001, 2, Rational(7, 2)) },
      -> { Date.jd(2451944.5) },
      -> { Date.ordinal(2001, 34.5) },
      -> { Date.commercial(2001, 5, Rational(3, 2)) },
      -> { d + 0.5 },
      -> { d + Rational(1, 2) },
      -> { d - 0.5 },
      -> { d - Rational(1, 2) },
      -> { d.next_day(0.5) },
      -> { d.prev_day(Rational(1, 2)) },
      -> { d.step(d + 1, 0.5).to_a },
    ].each do |pr|
      assert_deprecated_warn(pat, &pr)
    end

    dt = DateTime.new(2001, 2, 3)
    [
      -> { Date.new(2001, 2, 3.0) },
      -> { Date.jd(Rational(2451944)) },
      -> { d + 1 },
      -> { d + 1.0 },
      -> { d + Rational(2, 1) },
      -> { d - 1.0 },
      -> { d >> 1 },
      -> { d << 1 },
      -> { d.next_day(2) },
      -> { DateTime.new(2001, 2, 3.5) },
      -> { DateTime.jd(2451944.5) },
      -> { DateTime.ordinal(2001, 34.5) },
      -> { DateTime.commercial(2001, 5, Rational(3, 2)) },
      -> { dt + 0.5 },
      -> { dt - Rational(1, 2) },
      -> { dt.next_day(0.5) },
      -> { dt.step(dt + 1, 0.5).to_a },
    ].each do |pr|
      assert_deprecated_warn("", &pr)
    end
  end

  def test__plus__ex
    e = TypeError
    assert_raise(e) do
      Date.new(2000,2,29) + 'foo'
    end
    assert_raise(e) do
      DateTime.new(2000,2,29) + 'foo'
    end
    assert_raise(e) do
      Date.new(2000,2,29) + Time.mktime(2000,2,29)
    end
    assert_raise(e) do
      DateTime.new(2000,2,29) + Time.mktime(2000,2,29)
    end
    n = Rat.new
    assert_raise(e) do
      Timeout.timeout(1) {Date.new(2000,2,29) + n}
    end
    assert_raise(e) do
      Timeout.timeout(1) {DateTime.new(2000,2,29) + n}
    end
  end

  def test__minus
    d = Date.new(2000,3,1) - -1
    assert_equal([2000, 3, 2], [d.year, d.mon, d.mday])
    d = Date.new(2000,3,1) - 0
    assert_equal([2000, 3, 1], [d.year, d.mon, d.mday])
    d = Date.new(2000,3,1) - 1
    assert_equal([2000, 2, 29], [d.year, d.mon, d.mday])

    d = Date.new(2000,3,1) - Date.new(2000,2,29)
    assert_equal(1, d)
    d = Date.new(2000,2,29) - Date.new(2000,3,1)
    assert_equal(-1, d)

    d = DateTime.new(2000,3,1) - 1.to_r/2
    assert_equal([2000, 2, 29, 12, 0, 0],
		 [d.year, d.mon, d.mday, d.hour, d.min, d.sec])

    d = Date.new(2001,2,3) - DateTime.new(2001,2,3,0,0,0,'-11:00')
    assert_equal(-11.to_r/24, d)
  end

  def test__minus__ex
    e = TypeError
    assert_raise(e) do
      Date.new(2000,2,29) - 'foo'
    end
    assert_raise(e) do
      DateTime.new(2000,2,29) - 'foo'
    end
    assert_raise(e) do
      Date.new(2000,2,29) - Time.mktime(2000,2,29)
    end
    assert_raise(e) do
      DateTime.new(2000,2,29) - Time.mktime(2000,2,29)
    end
  end

  def test__compare
    assert_equal(0, (Date.new(2000,1,1) <=> Date.new(2000,1,1)))
    assert_equal(-1, (Date.new(2000,1,1) <=> Date.new(2000,1,2)))
    assert_equal(1, (Date.new(2000,1,2) <=> Date.new(2000,1,1)))
    assert_equal(0, (Date.new(2001,1,4,Date::JULIAN) <=>
		     Date.new(2001,1,17, Date::GREGORIAN)))
    assert_equal(0, (DateTime.new(2001,1,4,0,0,0,0,Date::JULIAN) <=>
		     DateTime.new(2001,1,17,0,0,0,0,Date::GREGORIAN)))
    assert_equal(0, (DateTime.new(2001,2,3,9,0,0,'+09:00') <=>
		     DateTime.new(2001,2,3,0,0,0,'+00:00')))
    assert_equal(-1, (DateTime.new(2001,2,3,0,0,0,'+09:00') <=>
		      DateTime.new(2001,2,2,16,0,0,'+00:00')))
    n = Class.new(Numeric) {def coerce(x) [self, x] end; def <=>(x) 5 end}.new
    assert_equal(1, (Date.new(2000,1,1) <=> n))
  end

  def test__compare_nan
    [Date.new(2000,1,1), DateTime.new(2000,1,1,12)].each do |d|
      assert_nil(d <=> Float::NAN)
      assert_equal(false, d == Float::NAN)
    end
  end

  def test_prev
    d = Date.new(2000,1,1)
    assert_raise(NoMethodError) do
      d.prev
    end
  end

  def test_prev_day
    d = Date.new(2001,1,1).prev_day
    assert_equal([2000, 12, 31], [d.year, d.mon, d.mday])
    d = Date.new(2001,1,1).prev_day(2)
    assert_equal([2000, 12, 30], [d.year, d.mon, d.mday])
    d = Date.new(2000,12,31).prev_day(-2)
    assert_equal([2001, 1, 2], [d.year, d.mon, d.mday])

    d = DateTime.new(2000,3,1).prev_day(1.to_r/2)
    assert_equal([2000, 2, 29, 12, 0, 0], [d.year, d.mon, d.mday, d.hour, d.min, d.sec])
  end

  def test_prev_month
    d = Date.new(2000,1,31) << -1
    assert_equal([2000, 2, 29], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31) << 1
    assert_equal([1999, 12, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31) << 12
    assert_equal([1999, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31) << 14
    assert_equal([1998, 11, 30], [d.year, d.mon, d.mday])

  end

  def test_prev_month__ex
    e = TypeError
    assert_raise(e) do
      Date.new(2000,1,31) << nil
    end
    assert_raise(e) do
      Date.new(2000,1,31) << '1'
    end
    assert_raise(e) do
      DateTime.new(2000,1,31) << nil
    end
  end

  def test_prev_month__2
    d = Date.new(2000,1,31).prev_month(-1)
    assert_equal([2000, 2, 29], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).prev_month
    assert_equal([1999, 12, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).prev_month(12)
    assert_equal([1999, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).prev_month(14)
    assert_equal([1998, 11, 30], [d.year, d.mon, d.mday])
  end

  def test_prev_year
    d = Date.new(2000,1,31).prev_year(-1)
    assert_equal([2001, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).prev_year
    assert_equal([1999, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).prev_year(10)
    assert_equal([1990, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).prev_year(100)
    assert_equal([1900, 1, 31], [d.year, d.mon, d.mday])
  end

  def test_next
    d = Date.new(2000,12,31).next
    assert_equal([2001, 1, 1], [d.year, d.mon, d.mday])
    d = Date.new(2000,12,31).succ
    assert_equal([2001, 1, 1], [d.year, d.mon, d.mday])

    d = Date.today
    d2 = d.next
    assert_equal(d, (d2 - 1))
    d = Date.today
    d2 = d.succ
    assert_equal(d, (d2 - 1))

    d = DateTime.now
    d2 = d.next
    assert_equal(d, (d2 - 1))
    d = DateTime.now
    d2 = d.succ
    assert_equal(d, (d2 - 1))
  end

  def test_next_day
    d = Date.new(2000,12,31).next_day
    assert_equal([2001, 1, 1], [d.year, d.mon, d.mday])
    d = Date.new(2000,12,31).next_day(2)
    assert_equal([2001, 1, 2], [d.year, d.mon, d.mday])
    d = Date.new(2001,1,1).next_day(-2)
    assert_equal([2000, 12, 30], [d.year, d.mon, d.mday])

    d = DateTime.new(2000,2,29).next_day(1.to_r/2)
    assert_equal([2000, 2, 29, 12, 0, 0], [d.year, d.mon, d.mday, d.hour, d.min, d.sec])
  end

  def test_next_month
    d = Date.new(2000,1,31) >> -1
    assert_equal([1999, 12, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31) >> 1
    assert_equal([2000, 2, 29], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31) >> 12
    assert_equal([2001, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31) >> 13
    assert_equal([2001, 2, 28], [d.year, d.mon, d.mday])
    d = Date.new(1582,9,10) >> 1
    assert_equal([1582, 10, 4], [d.year, d.mon, d.mday])
  end

  def test_next_month__ex
    e = TypeError
    assert_raise(e) do
      Date.new(2000,1,31) >> nil
    end
    assert_raise(e) do
      Date.new(2000,1,31) >> '1'
    end
    assert_raise(e) do
      DateTime.new(2000,1,31) >> nil
    end
  end

  def test_next_month__2
    d = Date.new(2000,1,31).next_month(-1)
    assert_equal([1999, 12, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).next_month
    assert_equal([2000, 2, 29], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).next_month(12)
    assert_equal([2001, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).next_month(13)
    assert_equal([2001, 2, 28], [d.year, d.mon, d.mday])
  end

  def test_next_year
    d = Date.new(2000,1,31).next_year(-1)
    assert_equal([1999, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).next_year
    assert_equal([2001, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).next_year(10)
    assert_equal([2010, 1, 31], [d.year, d.mon, d.mday])
    d = Date.new(2000,1,31).next_year(100)
    assert_equal([2100, 1, 31], [d.year, d.mon, d.mday])
  end

  def test_downto
    p = Date.new(2001,1,14)
    q = Date.new(2001,1,7)
    i = 0
    p.downto(q) do
      i += 1
    end
    assert_equal(8, i)
  end

  def test_downto__noblock
    p = Date.new(2001,1,14)
    q = Date.new(2001,1,7)
    e = p.downto(q)
    assert_equal(8, e.to_a.size)
  end

  def test_upto
    p = Date.new(2001,1,14)
    q = Date.new(2001,1,21)
    i = 0
    p.upto(q) do
      i += 1
    end
    assert_equal(8, i)
  end

  def test_upto__noblock
    p = Date.new(2001,1,14)
    q = Date.new(2001,1,21)
    e = p.upto(q)
    assert_equal(8, e.to_a.size)
  end

  def test_step
    p = Date.new(2001,1,14)
    q = Date.new(2001,1,21)
    i = 0
    p.step(q, 2) do
      i += 1
    end
    assert_equal(4, i)

    i = 0
    p.step(q) do
      i += 1
    end
    assert_equal(8, i)
  end

  def test_step__noblock
    p = Date.new(2001,1,14)
    q = Date.new(2001,1,21)
    e = p.step(q, 2)
    assert_equal(4, e.to_a.size)

    e = p.step(q)
    assert_equal(8, e.to_a.size)
  end

  def test_step__compare
    p = Date.new(2000, 1, 1)
    q = Date.new(1999, 12, 31)
    o = Object.new
    def o.<=>(*);end
    assert_raise(ArgumentError) {
      p.step(q, o).to_a
    }

    o = Object.new
    def o.<=>(*);2;end
    a = []
    p.step(q, o) {|d| a << d}
    assert_empty(a)
  end

  def test_step__incomparable_limit
    d = Date.new(2000,1,1)
    [Float::NAN, Object.new].each do |limit|
      no = proc {flunk("yielded for #{limit.inspect}")}
      assert_raise(ArgumentError) { d.upto(limit, &no) }
      assert_raise(ArgumentError) { d.downto(limit, &no) }
      assert_raise(ArgumentError) { d.step(limit, 1, &no) }
      assert_raise(ArgumentError) { d.step(limit, -1, &no) }
    end
  end
end
