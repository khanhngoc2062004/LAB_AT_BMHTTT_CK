require 'csv'
require 'fileutils'
require 'digest'

INPUT = 'results/coding_queue_template.csv'
OUTPUT = 'replication/analysis/pilot'
SEED = 2026
PER_QUESTION = 10
QUESTIONS = %w[q20 q22 q23 q24]

FileUtils.mkdir_p(OUTPUT)

rows = CSV.read(INPUT, headers: true)

required = %w[unit_id question text status]

missing = required - rows.headers
abort "Missing columns: #{missing.join(', ')}" unless missing.empty?

abort 'Expected 338 units' unless rows.size == 338

ids = rows.map { |r| r['unit_id'] }

abort 'Empty unit ID' if ids.any? { |id| id.to_s.strip.empty? }
abort 'Duplicate IDs' unless ids.uniq.size == ids.size

unless rows.all? { |r| r['status'] == 'PENDING' }
  abort 'Expected original PENDING queue'
end

rng = Random.new(SEED)

pilot = []

QUESTIONS.each do |question|
  group = rows.select { |r| r['question'] == question }
              .sort_by { |r| r['unit_id'] }

  abort "Not enough units: #{question}" if group.size < PER_QUESTION

  selected = group.sample(PER_QUESTION, random: rng)
                  .sort_by { |r| r['unit_id'] }

  pilot.concat(selected)

  puts "#{question}: #{selected.size}/#{group.size}"
end

pilot_ids = pilot.map { |r| r['unit_id'] }

remaining = rows.reject do |row|
  pilot_ids.include?(row['unit_id'])
end

abort 'Wrong pilot size' unless pilot.size == 40
abort 'Wrong remaining size' unless remaining.size == 298

files = %w[pilot_units.csv pilot_decisions.csv remaining_units.csv sampling_log.txt]

if files.any? { |name| File.exist?("#{OUTPUT}/#{name}") }
  abort 'Pilot files already exist. No files overwritten.'
end

CSV.open("#{OUTPUT}/pilot_units.csv", 'w') do |csv|
  csv << rows.headers
  pilot.each { |row| csv << row.fields }
end

CSV.open("#{OUTPUT}/remaining_units.csv", 'w') do |csv|
  csv << rows.headers
  remaining.each { |row| csv << row.fields }
end

CSV.open("#{OUTPUT}/pilot_decisions.csv", 'w') do |csv|
  csv << %w[
    unit_id question text relevance evidence_type
    open_code reference_codes emergent_theme
    evidence_quote rationale reviewer status
  ]

  pilot.each do |row|
    csv << [
      row['unit_id'],
      row['question'],
      row['text'],
      '', '', '', '', '', '', '', '',
      'PENDING'
    ]
  end
end

File.open("#{OUTPUT}/sampling_log.txt", 'w') do |file|
  file.puts "Method: Stratified random sampling"
  file.puts "Seed: #{SEED}"
  file.puts "Ruby version: #{RUBY_VERSION}"
  file.puts "Input: #{INPUT}"
  file.puts "SHA256: #{Digest::SHA256.file(INPUT).hexdigest}"
  file.puts "Population: #{rows.size}"
  file.puts "Pilot: #{pilot.size}"
  file.puts "Remaining: #{remaining.size}"
  file.puts "Units per question: #{PER_QUESTION}"
  file.puts "Selected IDs:"
  pilot_ids.each { |id| file.puts id }
end

puts "Total units: #{rows.size}"
puts "Pilot units: #{pilot.size}"
puts "Remaining units: #{remaining.size}"
puts 'PASS: No duplicate unit IDs'
puts 'PASS: Original queue preserved'
puts '=== PILOT PREPARATION COMPLETED ==='
