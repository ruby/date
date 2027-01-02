# frozen_string_literal: true
require 'test/unit'
require 'date'

class TestDateMarshal < Test::Unit::TestCase

  # Named so Marshal can dump them (an anonymous class cannot be marshalled).
  class TagDate < Date
    attr_accessor :tag
  end

  class TagDateTime < DateTime
    attr_accessor :tag, :note
  end

  def test_marshal
    d = Date.new
    m = Marshal.dump(d)
    d2 = Marshal.load(m)
    assert_equal(d, d2)
    assert_equal(d.start, d2.start)
    assert_instance_of(String, d2.to_s)

    d = Date.today
    m = Marshal.dump(d)
    d2 = Marshal.load(m)
    assert_equal(d, d2)
    assert_equal(d.start, d2.start)
    assert_instance_of(String, d2.to_s)

    d = DateTime.now
    m = Marshal.dump(d)
    d2 = Marshal.load(m)
    assert_equal(d, d2)
    assert_equal(d.start, d2.start)
    assert_instance_of(String, d2.to_s)

    d = Date.today
    a = d.marshal_dump
    d.freeze
    assert(d.frozen?)
    expected_error = defined?(FrozenError) ? FrozenError : RuntimeError
    assert_raise(expected_error){d.marshal_load(a)}

    d = DateTime.now
    a = d.marshal_dump
    d.freeze
    assert(d.frozen?)
    expected_error = defined?(FrozenError) ? FrozenError : RuntimeError
    assert_raise(expected_error){d.marshal_load(a)}

    d = Date.new(2001, 2, 3)
    m = Marshal.dump(d)
    d2 = Marshal.load(m)
    assert_equal(d, d2)
    assert_equal(d.start, d2.start)
    assert_instance_of(String, d2.to_s)

    # Date no longer supports a fractional day.
    assert_raise(Date::Error) { Date.new + 1/2r }
  end

  def test_marshal_nth
    [Date.new(-123456,7,8), Date.new(2**40,3,31)].each do |d|
      assert_equal(d, Marshal.load(Marshal.dump(d)))
    end

    s = "\x04\bU:\tDate[\vi\xFAi\x04\xF4)#\ni\x00i\x00i\x00f\f2299161".b
    assert_equal(Date.new(-123456,7,8), Marshal.load(s))
  end

  def test_marshal_dump_matches_c_wire_format
    # The C extension stores jd split into (nth, jd-within-one-period) so the
    # stored jd stays in range; dumping the full jd with nth=0 (as we used to)
    # produces bytes the C extension refuses to load for a far date. Expected
    # values verified against the C extension 3.7.1.
    assert_equal([0, 2451944, 0, 0, 0, 2299161.0], Date.new(2001, 2, 3).marshal_dump)
    assert_equal([0, 2440588, 0, 0, 0, 2299161.0], Date.new(1970, 1, 1).marshal_dump)
    assert_equal([-1, 213342525, 0, 0, 0, 2299161.0], Date.new(-5000, 1, 1).marshal_dump)
    assert_equal([1, 7418843, 0, 0, 0, 2299161.0], Date.new(600000, 1, 1).marshal_dump)
    assert_equal([-1, 170076660, 0, 0, 0, 2299161.0], Date.new(-123456, 7, 8).marshal_dump)

    # DateTime dumps the UTC instant (local time minus the offset); the same
    # nth/jd split applies.
    assert_equal([0, 2451943, 68706, 0, 32400, 2299161.0],
                 DateTime.new(2001, 2, 3, 4, 5, 6, '+09:00').marshal_dump)
    assert_equal([-1, 170076659, 57723, 0, 32400, 2299161.0],
                 DateTime.new(-123456, 7, 8, 1, 2, 3, '+09:00').marshal_dump)

    # Byte-for-byte parity with the C extension's own dump (the very bytes the
    # load direction is tested against in test_marshal_nth), proving a Ruby
    # dump round-trips through the C extension.
    c_bytes = "\x04\bU:\tDate[\vi\xFAi\x04\xF4)#\ni\x00i\x00i\x00f\f2299161".b
    assert_equal(c_bytes, Marshal.dump(Date.new(-123456, 7, 8)))
  end

  def test_marshal_preserves_subclass_ivars
    # The C extension keeps a Date's state off-object, so a subclass's own
    # instance variables are generic ivars it copies through Marshal in both
    # directions. Match that: extra ivars must survive a dump/load round trip
    # (verified against the C extension 3.7.1, which returns "hello"/"x"/"y").
    d = TagDate.new(2001, 2, 3)
    d.tag = "hello"
    d2 = Marshal.load(Marshal.dump(d))
    assert_equal("hello", d2.tag)
    assert_equal(d, d2)
    assert_instance_of(TagDate, d2)

    t = TagDateTime.new(2001, 2, 3, 4, 5, 6, '+09:00')
    t.tag = "x"
    t.note = "y"
    t2 = Marshal.load(Marshal.dump(t))
    assert_equal("x", t2.tag)
    assert_equal("y", t2.note)
    assert_equal(t, t2)
    assert_equal(t.offset, t2.offset)

    # A subclass instance with no extra ivars still round-trips.
    e = TagDate.new(2001, 2, 3)
    e2 = Marshal.load(Marshal.dump(e))
    assert_nil(e2.tag)
    assert_equal(e, e2)
  end

  def test_marshal_load_old_format_offset
    d = DateTime.allocate
    d.marshal_load([Rational(0), Rational(1, 24), Date::ITALY])
    assert_equal(Rational(1, 24), d.offset)

    d = DateTime.allocate
    d.marshal_load([Rational(0), 1, Date::ITALY])
    assert_equal(1, d.offset)

    d = DateTime.allocate
    assert_warning(/invalid offset/) do
      d.marshal_load([Rational(0), 5, Date::ITALY])
    end
    assert_equal(0, d.offset)

    d = DateTime.allocate
    assert_warning(/invalid offset/) do
      d.marshal_load([Rational(0), -5, Date::ITALY])
    end
    assert_equal(0, d.offset)
  end

  def test_marshal_load_old_format_float
    d = DateTime.allocate
    d.marshal_load([0.25, 0, Date::ITALY])
    d2 = DateTime.jd(0, 18)
    assert_equal(d2, d)
    assert_equal(d2.hash, d.hash)
    assert_equal(d, Marshal.load(Marshal.dump(d)))
  end

  def test_marshal_load_old_format_invalid_types
    d = DateTime.allocate
    num = Class.new(Numeric).new
    assert_raise(TypeError) { d.marshal_load(["0", 0, Date::ITALY]) }
    assert_raise(TypeError) { d.marshal_load([nil, 0, Date::ITALY]) }
    assert_raise(TypeError) { d.marshal_load([num, 0, Date::ITALY]) }
    assert_raise(TypeError) { d.marshal_load([0, "0", Date::ITALY]) }
    assert_raise(TypeError) { d.marshal_load([0, nil, Date::ITALY]) }
    assert_raise(TypeError) { d.marshal_load([0, num, Date::ITALY]) }
    assert_raise(TypeError) { d.marshal_load([0, 0, "0"]) }
    assert_raise(TypeError) { d.marshal_load([0, 0, nil]) }
    assert_raise(TypeError) { d.marshal_load(["0", Date::ITALY]) }
    assert_raise(TypeError) { d.marshal_load([nil, Date::ITALY]) }
    assert_raise(TypeError) { d.marshal_load([num, Date::ITALY]) }

    d = DateTime.allocate.marshal_load([Rational(4903089, 2), Rational(3, 8), Date::ITALY])
    assert_equal(DateTime.new(2000, 1, 1, 9, 0, 0, "+09:00"), d)
    assert_equal(Rational(3, 8), d.offset)
    d = DateTime.allocate.marshal_load([Rational(4903089, 2), 0.375, Date::ITALY])
    assert_equal(Rational(3, 8), d.offset)
    d = Date.allocate.marshal_load([Rational(4903089, 2), 0, -Date::Infinity.new])
    assert_equal(Date.new(2000, 1, 1), d)
    assert_equal(Date::GREGORIAN, d.start)
    d = Date.allocate.marshal_load([2451545, Date::ITALY])
    assert_equal(Date.new(2000, 1, 1), d)
    assert_equal(Date::ITALY, d.start)
    d = Date.allocate.marshal_load([2451545, true])
    assert_equal(Date.new(2000, 1, 1), d)
    assert_equal(Date::GREGORIAN, d.start)
  end

  def test_memsize
    require 'objspace'
    t = DateTime.new(2018, 11, 13)
    size = ObjectSpace.memsize_of(t)
    t2 = Marshal.load(Marshal.dump(t))
    assert_equal(t, t2)
    assert_equal(size, ObjectSpace.memsize_of(t2), "not reallocated but memsize changed")
  end

  def test_marshal_load_invalid_types
    d = Date.allocate
    assert_raise(TypeError) { d.marshal_load([1.5, 0, 0, 0, 0, 0.0]) }
    assert_raise(TypeError) { d.marshal_load([Rational(1, 2), 0, 0, 0, 0, 0.0]) }
    assert_raise(TypeError) { d.marshal_load(["1", 0, 0, 0, 0, 0.0]) }
    assert_raise(TypeError) { d.marshal_load([nil, 0, 0, 0, 0, 0.0]) }
    assert_raise(TypeError) { d.marshal_load([0, 0, 0, 1.5, 0, 0.0]) }
    assert_raise(TypeError) { d.marshal_load([0, 0, 0, "0", 0, 0.0]) }
    assert_raise(TypeError) { d.marshal_load([0, 0, 0, Date.new(2000), 0, 0.0]) }
    assert_raise(Date::Error) { d.marshal_load([0, 0, 86400, 0, 0, 2299161.0]) }
    assert_raise(Date::Error) { d.marshal_load([0, 0, 0, -1, 0, 2299161.0]) }
    assert_raise(Date::Error) { d.marshal_load([0, 0, 0, 1_000_000_000, 0, 2299161.0]) }
    assert_raise(Date::Error) { d.marshal_load([0, -2, 0, 0, 0, 2299161.0]) }
    assert_raise(Date::Error) { d.marshal_load([0, 213447756, 0, 0, 0, 2299161.0]) }
    assert_raise(Date::Error) { d.marshal_load([0, 0, 0, 0, 86401, 2299161.0]) }
    assert_raise(Date::Error) { d.marshal_load([0, 0, 0, 0, 0, 0.0]) }
    assert_raise(Date::Error) { d.marshal_load([0, 0, 0, 0, 0, Float::NAN]) }
    assert_equal(Date.new(2000, 1, 1), d.marshal_load([0, 2451545, 0, 0, 0, 2299161.0]))
    dt = DateTime.allocate.marshal_load([0, 2451545, 0, Rational(1_000_000_000, 3), 0, 2299161.0])
    assert_equal(Rational(1, 3), dt.sec_fraction)
    assert_equal(Date.new(10**20), Date.allocate.marshal_load(Date.new(10**20).marshal_dump))
    [
      DateTime.new(-4712, 1, 1, 0, 0, 0, "+12:00"),
      DateTime.jd(213447716, 23, 59, 59, "-12:00"),
      DateTime.jd(-213447716, 23, 59, 59, "-12:00"),
      DateTime.new(-4712, 1, 1, 0, 0, 0, 1),
      DateTime.new(-4713, 12, 31, 23, 59, 59, -1, Date::GREGORIAN),
      Date.new(-4713, 12, 31, Date::GREGORIAN),
      Date.new(579687, 12, 31, Date::GREGORIAN),
      DateTime.new(2001, 2, 3, 4, 5, 6, Rational(1)),
      Date.new(2001, 2, 3, Date::GREGORIAN),
      Date.new(2001, 2, 3, Date::JULIAN),
    ].each do |x|
      assert_equal(x, x.class.allocate.marshal_load(x.marshal_dump))
    end
  end

  def test_marshal_load_yaml_marshalable
    require "yaml"
    doc = "--- !ruby/marshalable:Date\n0: 0\n0: !ruby/marshalable:Date {1.5: 0, 0: 0, 0: 0.0}\n0: 0.0\n"
    # Psych before 3.3.2 has no unsafe_load, and its load is unrestricted
    load = YAML.respond_to?(:unsafe_load) ? :unsafe_load : :load
    assert_raise(TypeError) { YAML.public_send(load, doc) }
  end
end
