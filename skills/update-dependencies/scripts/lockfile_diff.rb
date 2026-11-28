#!/usr/bin/env ruby
# Lists every gem that changed between two revisions of a Gemfile.lock.
#
# Usage: lockfile_diff.rb OLD_REV [NEW_REV] [--lockfile PATH] [--no-fetch]
#   OLD_REV   git revision to compare from (e.g. origin/main)
#   NEW_REV   git revision to compare to; defaults to the working tree
#   --lockfile  path to the lockfile, relative to the repo root (default Gemfile.lock)
#   --no-fetch  skip the RubyGems API lookup for changelog links
#
# Prints a Markdown table: gem, old, new, bump (major/minor/patch/added/removed/git),
# direct or transitive, and a changelog or source link.

require "bundler"
require "json"
require "net/http"
require "open3"

args = ARGV.dup
lockfile = "Gemfile.lock"
fetch = true
if (i = args.index("--lockfile"))
  lockfile = args.delete_at(i + 1)
  args.delete_at(i)
end
fetch = false if args.delete("--no-fetch")

old_rev, new_rev = args
abort "usage: lockfile_diff.rb OLD_REV [NEW_REV] [--lockfile PATH] [--no-fetch]" unless old_rev

def read_lockfile(rev, path)
  return File.read(path) if rev.nil?

  out, status = Open3.capture2("git", "show", "#{rev}:#{path}")
  abort "could not read #{path} at #{rev}" unless status.success?
  out
end

def specs(contents)
  parser = Bundler::LockfileParser.new(contents)
  by_name = parser.specs.group_by(&:name).transform_values do |list|
    spec = list.first
    revision = spec.source.respond_to?(:revision) ? spec.source.revision : nil
    { version: spec.version, git: spec.source.is_a?(Bundler::Source::Git), revision: revision }
  end
  [by_name, parser.dependencies.keys]
end

def bump(old_version, new_version)
  a = old_version.segments
  b = new_version.segments
  return "major" if a[0] != b[0]
  return "major" if a[0].zero? && a[1] != b[1] # 0.x minors are breaking by convention
  return "minor" if a[1] != b[1]

  "patch"
end

def links(name)
  uri = URI("https://rubygems.org/api/v1/gems/#{name}.json")
  response = Net::HTTP.get_response(uri)
  return "" unless response.is_a?(Net::HTTPSuccess)

  data = JSON.parse(response.body)
  data["changelog_uri"] || data["source_code_uri"] || data["homepage_uri"] || ""
rescue StandardError
  ""
end

old_specs, = specs(read_lockfile(old_rev, lockfile))
new_specs, direct = specs(read_lockfile(new_rev, lockfile))

rows = (old_specs.keys | new_specs.keys).sort.filter_map do |name|
  before = old_specs[name]
  after = new_specs[name]
  next if before && after && before[:version] == after[:version] && before[:revision] == after[:revision]

  kind =
    if before.nil? then "added"
    elsif after.nil? then "removed"
    elsif after[:git] && before[:version] == after[:version] then "git"
    elsif after[:version] < before[:version] then "downgrade"
    else bump(before[:version], after[:version])
    end

  show = ->(s) { s.nil? ? "" : (s[:git] ? "#{s[:version]} (#{s[:revision].to_s[0, 7]})" : s[:version].to_s) }
  link = fetch && after && !after[:git] ? links(name) : ""
  [name, show.(before), show.(after), kind, direct.include?(name) ? "direct" : "transitive", link]
end

order = %w[major downgrade minor patch git added removed]
rows.sort_by! { |r| [order.index(r[3]) || 99, r[4] == "direct" ? 0 : 1, r[0]] }

puts "| Gem | Old | New | Bump | Dependency | Changelog |"
puts "|---|---|---|---|---|---|"
rows.each { |r| puts "| #{r.join(' | ')} |" }
puts
counts = rows.map { |r| r[3] }.tally
puts counts.map { |k, v| "#{v} #{k}" }.join(", ")
