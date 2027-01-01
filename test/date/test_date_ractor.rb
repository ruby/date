# frozen_string_literal: true
require 'test/unit'
require 'date'

class TestDateParseRactor < Test::Unit::TestCase
  def code(klass = Date, share: false)
    <<~RUBY.gsub('Date', klass.name)
      share = #{share}
      d = Date.parse('Aug 23:55')
      Ractor.make_shareable(d) if share
      d2, d3 = Ractor.new(d) { |d| [d, Date.parse(d.to_s)] }.value
      if share
        assert_same d, d2
      else
        assert_equal d, d2
      end
      assert_equal d, d3
    RUBY
  end

  def test_date_ractor
    assert_ractor(code                       , require: 'date')
    assert_ractor(code(          share: true), require: 'date')
    assert_ractor(code(DateTime             ), require: 'date')
    assert_ractor(code(DateTime, share: true), require: 'date')
  end

  def test_complete_frags_ractor
    # Date.parse/DateTime.strptime reach fragment completion, which reads the
    # private COMPLETE_FRAGS_TAB constant; its nested arrays must be shareable
    # so these work inside a Ractor.
    assert_ractor(<<~'RUBY', require: 'date')
      civil = Ractor.new { Date.parse('2001-02-03') }.value
      assert_equal(Date.new(2001, 2, 3), civil)

      wnum = Ractor.new { Date.parse('2001-W05-6') }.value
      assert_equal(Date.new(2001, 2, 3), wnum)

      wday = Ractor.new { Date.parse('Sat').wday }.value
      assert_equal(6, wday)

      tm = Ractor.new { DateTime.strptime('10:20', '%H:%M') }.value
      assert_equal([10, 20], [tm.hour, tm.min])
    RUBY
  end

  def test_jisx0301_ractor
    # DateTime#jisx0301 reads the private ERA_TABLE constant; its entries must
    # be shareable so the lookup works inside a Ractor.
    assert_ractor(<<~'RUBY', require: 'date')
      s = Ractor.new { DateTime.new(2001, 2, 3, 4, 5, 6).jisx0301 }.value
      assert_equal('H13.02.03T04:05:06+00:00', s)
    RUBY
  end
end
