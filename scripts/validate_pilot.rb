require 'csv'

base = 'replication/analysis/pilot'

original = CSV.read(
  "#{base}/pilot_units.csv",
  headers: true
)

proposed = CSV.read(
  "#{base}/pilot_decisions_proposed.csv",
  headers: true,
  encoding: 'bom|utf-8'
)

abort 'FAIL: Expected 40 original units' unless original.size == 40
abort 'FAIL: Expected 40 proposed units' unless proposed.size == 40

ids = proposed.map { |r| r['unit_id'] }

abort 'FAIL: Duplicate IDs' unless ids.uniq.size == ids.size

source = original.to_h do |row|
  [row['unit_id'], row]
end

abort 'FAIL: ID mismatch' unless ids.sort == source.keys.sort

valid_codes = Dir.glob(
  'replication/codebook/*_codebook.csv'
).flat_map do |path|
  CSV.read(path, headers: true).map { |r| r['code_id'] }
end

proposed.each do |row|
  id = row['unit_id']
  old = source.fetch(id)

  abort "FAIL: Changed text #{id}" unless row['text'] == old['text']

  abort "FAIL: Changed question #{id}" unless row['question'] == old['question']

  codes = row['reference_codes'].to_s.split(';')

  invalid = codes - valid_codes

  abort "FAIL: Invalid codes #{id}" unless invalid.empty?

  abort "FAIL: Missing rationale #{id}" if row['rationale'].to_s.strip.empty?

  quote = row['evidence_quote'].to_s

  abort "FAIL: Invalid evidence #{id}" if quote.empty? || !old['text'].include?(quote)

  abort "FAIL: Unexpected status #{id}" unless row['status'] == 'NEEDS_REVIEW'
end

puts 'PASS: 40 original units preserved'
puts 'PASS: No duplicate IDs'
puts 'PASS: Original response text preserved'
puts 'PASS: Original questions preserved'
puts 'PASS: All reference codes valid'
puts 'PASS: All rationales present'
puts 'PASS: All evidence matches source'
puts 'PASS: No unauthorized approvals'

puts
puts 'Relevance distribution:'

proposed.group_by { |r| r['relevance'] }.each do |key, rows|
  puts "#{key}: #{rows.size}"
end

puts
puts 'Review status:'

proposed.group_by { |r| r['status'] }.each do |key, rows|
  puts "#{key}: #{rows.size}"
end

puts '=== PILOT VALIDATION COMPLETED ==='
