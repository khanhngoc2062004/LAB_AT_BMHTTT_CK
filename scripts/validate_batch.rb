require 'csv'
require 'digest'

batch = ARGV[0]

abort 'Usage: ruby scripts/validate_batch.rb 01' unless
  %w[01 02 03 04 05 06].include?(batch)

base = "replication/analysis/batches/batch_#{batch}"

original = CSV.read(
  "#{base}/units.csv",
  headers: true,
  encoding: 'bom|utf-8'
)

proposed = CSV.read(
  "#{base}/batch#{batch}_decisions_proposed.csv",
  headers: true,
  encoding: 'bom|utf-8'
)

manifest = CSV.read(
  'replication/analysis/batches/manifest.csv',
  headers: true
)

entry = manifest.find do |row|
  row['batch'] == "batch_#{batch}"
end

abort 'Batch missing from manifest' unless entry

expected = entry['units'].to_i

actual_hash = Digest::SHA256.file(
  "#{base}/units.csv"
).hexdigest

abort 'SHA256 mismatch' unless actual_hash == entry['sha256']

abort 'Original count mismatch' unless original.size == expected
abort 'Proposed count mismatch' unless proposed.size == expected

ids = proposed.map { |r| r['unit_id'] }

abort 'Duplicate IDs' unless ids.uniq.size == expected

source = original.to_h { |r| [r['unit_id'], r] }

abort 'ID mismatch' unless ids.sort == source.keys.sort

valid_codes = []

Dir.glob('replication/codebook/*_codebook.csv').each do |path|
  CSV.read(
    path,
    headers: true,
    encoding: 'bom|utf-8'
  ).each do |row|
    valid_codes << row['code_id'].to_s.strip
  end
end

abort 'Invalid codebook size' unless
  valid_codes.size == 33 && valid_codes.uniq.size == 33

proposed.each do |row|
  id = row['unit_id']
  old = source.fetch(id)

  abort "Changed text: #{id}" unless
    row['text'] == old['text']

  abort "Changed question: #{id}" unless
    row['question'] == old['question']

  codes = row['reference_codes'].to_s
             .split(';').map(&:strip)
             .reject(&:empty?)

  invalid = codes - valid_codes

  abort "Invalid codes: #{id}: #{invalid.inspect}" unless
    invalid.empty?

  abort "Duplicate code: #{id}" unless
    codes.uniq.size == codes.size

  abort "Invalid relevance: #{id}" unless
    %w[RELEVANT PARTIAL IRRELEVANT INSUFFICIENT]
      .include?(row['relevance'])

  abort "Invalid evidence type: #{id}" unless
    %w[EXPERIENCE ADVICE PERCEPTION BARRIER MIXED UNCLEAR]
      .include?(row['evidence_type'])

  quote = row['evidence_quote'].to_s

  abort "Invalid evidence: #{id}" if
    quote.empty? || !old['text'].include?(quote)

  abort "Missing rationale: #{id}" if
    row['rationale'].to_s.strip.empty?

  abort "Missing open code: #{id}" if
    row['open_code'].to_s.strip.empty?

  abort "Unauthorized approval: #{id}" unless
    row['status'] == 'NEEDS_REVIEW'

  abort "Unexpected reviewer: #{id}" unless
    row['reviewer'].to_s.strip.empty?
end

puts "PASS: Batch #{batch}"
puts 'PASS: SHA256 verified'
puts "PASS: #{expected} original units preserved"
puts 'PASS: No duplicate IDs'
puts 'PASS: Original questions preserved'
puts 'PASS: Original text preserved'
puts 'PASS: Loaded 33 reference codes'
puts 'PASS: All reference codes valid'
puts 'PASS: Evidence and rationale valid'
puts 'PASS: No unauthorized approvals'

puts
puts 'Relevance distribution:'

proposed.group_by { |r| r['relevance'] }.each do |key, items|
  puts "#{key}: #{items.size}"
end

puts
puts 'Evidence distribution:'

proposed.group_by { |r| r['evidence_type'] }.each do |key, items|
  puts "#{key}: #{items.size}"
end

puts
puts "NEEDS_REVIEW: #{proposed.size}"
puts '=== BATCH VALIDATION COMPLETED ==='
