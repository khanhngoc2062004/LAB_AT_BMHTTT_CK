require 'csv'
require 'fileutils'
require 'digest'

BASE = 'replication/analysis/pilot'
INPUT = "#{BASE}/remaining_units.csv"
OUTPUT = 'replication/analysis/batches'
BATCH_SIZE = 50

rows = CSV.read(INPUT, headers: true)

pilot = CSV.read(
  "#{BASE}/pilot_units.csv",
  headers: true
)

original = CSV.read(
  'results/coding_queue_template.csv',
  headers: true
)

abort 'Expected 298 remaining units' unless rows.size == 298
abort 'Expected 40 pilot units' unless pilot.size == 40
abort 'Expected 338 original units' unless original.size == 338

ids = rows.map { |r| r['unit_id'] }
pilot_ids = pilot.map { |r| r['unit_id'] }
original_ids = original.map { |r| r['unit_id'] }

abort 'Duplicate remaining IDs' unless ids.uniq.size == 298
abort 'Duplicate pilot IDs' unless pilot_ids.uniq.size == 40
abort 'Duplicate original IDs' unless original_ids.uniq.size == 338

abort 'Pilot overlap detected' unless (ids & pilot_ids).empty?

unless (ids + pilot_ids).sort == original_ids.sort
  abort 'Dataset coverage mismatch'
end

source = original.to_h do |row|
  [row['unit_id'], row]
end

(rows.to_a.drop(1) if false)

[rows, pilot].each do |table|
  table.each do |row|
    old = source.fetch(row['unit_id'])

    unless row['text'] == old['text'] &&
           row['question'] == old['question']
      abort "Changed source: #{row['unit_id']}"
    end
  end
end

FileUtils.mkdir_p(OUTPUT)

unless Dir.children(OUTPUT).empty?
  abort 'Batch directory is not empty. No files overwritten.'
end

batches = rows.each_slice(BATCH_SIZE).to_a

expected = [50, 50, 50, 50, 50, 48]

abort 'Unexpected batch sizes' unless batches.map(&:size) == expected

manifest = []

batches.each_with_index do |batch, index|
  name = format('batch_%02d', index + 1)
  folder = "#{OUTPUT}/#{name}"

  FileUtils.mkdir_p(folder)

  units_path = "#{folder}/units.csv"
  decisions_path = "#{folder}/decisions.csv"

  CSV.open(units_path, 'w') do |csv|
    csv << rows.headers
    batch.each { |row| csv << row.fields }
  end

  CSV.open(decisions_path, 'w') do |csv|
    csv << %w[
      unit_id question text relevance evidence_type
      open_code reference_codes emergent_theme
      evidence_quote rationale reviewer status
    ]

    batch.each do |row|
      csv << [
        row['unit_id'],
        row['question'],
        row['text'],
        '', '', '', '', '', '', '', '',
        'PENDING'
      ]
    end
  end

  manifest << [
    name,
    batch.size,
    Digest::SHA256.file(units_path).hexdigest,
    'PENDING'
  ]

  puts "#{name}: #{batch.size} units"
end

CSV.open("#{OUTPUT}/manifest.csv", 'w') do |csv|
  csv << %w[batch units sha256 status]
  manifest.each { |row| csv << row }
end

puts
puts 'PASS: 298 remaining units'
puts 'PASS: No duplicate IDs'
puts 'PASS: No overlap with pilot'
puts 'PASS: Full coverage of 338 units'
puts 'PASS: Original text preserved'
puts 'PASS: No automatic coding'
puts '=== BATCH PREPARATION COMPLETED ==='
