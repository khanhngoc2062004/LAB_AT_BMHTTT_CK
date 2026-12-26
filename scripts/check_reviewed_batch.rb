require 'csv'
require 'digest'

batch = ARGV[0]

abort 'Usage: ruby scripts/check_reviewed_batch.rb 03' unless
  %w[01 02 03 04 05 06].include?(batch)

base = "replication/analysis/batches/batch_#{batch}"

def load_csv(path)
  CSV.read(path, headers: true, encoding: 'bom|utf-8')
end

original = load_csv("#{base}/units.csv")
proposed = load_csv("#{base}/batch#{batch}_decisions_proposed.csv")
reviewed = load_csv("#{base}/batch#{batch}_decisions_reviewed.csv")

manifest = load_csv(
  'replication/analysis/batches/manifest.csv'
)

entry = manifest.find do |r|
  r['batch'] == "batch_#{batch}"
end

abort 'Missing manifest entry' unless entry

expected = entry['units'].to_i

abort 'SHA256 mismatch' unless
  Digest::SHA256.file("#{base}/units.csv").hexdigest == entry['sha256']

[original, proposed, reviewed].each do |table|
  abort 'Invalid row count' unless table.size == expected

  ids = table.map { |r| r['unit_id'] }

  abort 'Duplicate IDs' unless ids.uniq.size == expected
end

source = original.to_h { |r| [r['unit_id'], r] }
previous = proposed.to_h { |r| [r['unit_id'], r] }

abort 'Proposal ID mismatch' unless
  previous.keys.sort == source.keys.sort

abort 'Reviewed ID mismatch' unless
  reviewed.map { |r| r['unit_id'] }.sort == source.keys.sort

valid_codes = Dir.glob(
  'replication/codebook/*_codebook.csv'
).flat_map do |path|
  load_csv(path).map { |r| r['code_id'] }
end

abort 'Invalid codebook' unless
  valid_codes.size == 33 && valid_codes.uniq.size == 33

fields = %w[
  relevance evidence_type open_code reference_codes
  emergent_theme evidence_quote rationale
]

changed = 0

reviewed.each do |row|
  id = row['unit_id']
  old = source.fetch(id)
  proposal = previous.fetch(id)

  abort "Changed text: #{id}" unless
    row['text'] == old['text']

  abort "Changed question: #{id}" unless
    row['question'] == old['question']

  changed += 1 if fields.any? do |field|
    row[field].to_s != proposal[field].to_s
  end

  next unless %w[REVIEWED EXCLUDED].include?(row['status'])

  abort "Missing reviewer: #{id}" if
    row['reviewer'].to_s.strip.empty?

  abort "Missing rationale: #{id}" if
    row['rationale'].to_s.strip.empty?

  next if row['status'] == 'EXCLUDED'

  codes = row['reference_codes'].to_s
             .split(';').map(&:strip)
             .reject(&:empty?)

  abort "Invalid codes: #{id}" unless
    (codes - valid_codes).empty?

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
end

pending = reviewed.count do |row|
  !%w[REVIEWED EXCLUDED].include?(row['status'])
end

eligible = reviewed.count do |row|
  row['status'] == 'REVIEWED' &&
    %w[RELEVANT PARTIAL].include?(row['relevance'])
end

puts "PASS: Batch #{batch}"
puts 'PASS: SHA256 verified'
puts 'PASS: Original data preserved'
puts 'PASS: Reviewed codes and evidence valid'
puts "Total: #{reviewed.size}"
puts "Changed decisions: #{changed}"
puts "Unchanged decisions: #{reviewed.size - changed}"
puts "Eligible units: #{eligible}"

reviewed.group_by { |r| r['status'] }.each do |status, items|
  puts "#{status}: #{items.size}"
end

puts "Remaining review: #{pending}"

if pending.zero?
  puts "=== BATCH #{batch} HUMAN REVIEW COMPLETED ==="
else
  puts "=== BATCH #{batch} REVIEW IN PROGRESS ==="
end
