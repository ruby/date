require "bundler/gem_tasks"
require "rake/testtask"

# Pure Ruby — no compilation needed
Rake::TestTask.new(:test) do |t|
  t.libs << "lib"
  t.libs << "test/lib"
  t.ruby_opts << "-rhelper"
  t.test_files = FileList['test/**/test_*.rb']
end

task :compile  # no-op, kept for compatibility

task :default => [:compile, :test]

# Regenerate lib/date/zonetab.rb (the timezone-abbreviation table) from its
# source list. This replaces the former ext/date/prereq.mk make target now
# that the library is pure Ruby and has no C build step to hook into.
desc "Regenerate lib/date/zonetab.rb from tool/zonetab.list"
task :zonetab do
  ruby "tool/generate-zonetab.rb", "tool/zonetab.list", "lib/date/zonetab.rb"
end

desc "Refresh tool/zonetab.list from timeanddate.com, then regenerate zonetab.rb (requires nokogiri)"
task :"update-abbr" do
  # update-abbr.rb reads and rewrites zonetab.list in its working directory.
  ruby "-C", "tool", "update-abbr.rb"
  Rake::Task[:zonetab].invoke
end
