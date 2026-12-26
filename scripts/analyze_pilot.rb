require 'csv'
require 'fileutils'

BASE = 'replication/analysis/pilot'
OUTPUT = 'results/qualitative/pilot'

FileUtils.mkdir_p(OUTPUT)

original = CSV.read(
  "#{BASE}/pilot_units.csv",
  headers: true
)

proposed = CSV.read(
  "#{BASE}/pilot_decisions_proposed.csv",
  headers: true,
  encoding: 'bom|utf-8'
)

reviewed = CSV.read(
  "#{BASE}/pilot_decisions_reviewed.csv",
  headers: true,
  encoding: 'bom|utf-8'
)

abort 'FAIL: Expected 40 reviewed units' unless reviewed.size == 40

source = original.to_h { |r| [r['unit_id'], r] }
before = proposed.to_h { |r| [r['unit_id'], r] }

ids = reviewed.map { |r| r['unit_id'] }

abort 'FAIL: Duplicate IDs' unless ids.uniq.size == 40
abort 'FAIL: ID mismatch' unless ids.sort == source.keys.sort
abort 'FAIL: Proposal ID mismatch' unless ids.sort == before.keys.sort

codebook = {}

codebook_files = %w[
  replication/codebook/knowledge_codebook.csv
  replication/codebook/motivation_codebook.csv
  replication/codebook/amotivation_codebook.csv
]

codebook_files.each do |path|
  abort "Missing codebook: #{path}" unless File.exist?(path)

  CSV.read(
    path,
    headers: true,
    encoding: 'bom|utf-8'
  ).each do |row|
    id = row['code_id'].to_s.strip
    name = row['code_name'].to_s.strip

    abort "Empty code ID: #{path}" if id.empty?
    abort "Duplicate code ID: #{id}" if codebook.key?(id)

    codebook[id] = name
  end
end

abort "Expected 33 codes, found #{codebook.size}" unless codebook.size == 33

puts "PASS: Loaded #{codebook.size} reference codes"

fields = %w[
  relevance evidence_type open_code
  reference_codes emergent_theme
  evidence_quote rationale
]

changed = 0

reviewed.each do |row|
  id = row['unit_id']
  old = source.fetch(id)

  abort "Changed text: #{id}" unless row['text'] == old['text']
  abort "Changed question: #{id}" unless row['question'] == old['question']

  unless %w[REVIEWED EXCLUDED].include?(row['status'])
    abort "Unfinished review: #{id}"
  end

  abort "Missing reviewer: #{id}" if row['reviewer'].to_s.strip.empty?

  codes = row['reference_codes'].to_s.split(';').map(&:strip)

  invalid = codes - codebook.keys
  abort "Invalid code at #{id}: #{invalid.inspect}" unless invalid.empty?

  if row['status'] == 'REVIEWED'
    quote = row['evidence_quote'].to_s

    abort "Invalid evidence: #{id}" if quote.empty? || !row['text'].include?(quote)
  end

  changed += 1 if fields.any? do |field|
    row[field].to_s != before[id][field].to_s
  end
end

eligible = reviewed.select do |row|
  row['status'] == 'REVIEWED' &&
    %w[RELEVANT PARTIAL].include?(row['relevance'])
end

def write_counts(path, rows, field)
  counts = rows.group_by { |r| r[field] }

  CSV.open(path, 'w') do |csv|
    csv << [field, 'count', 'denominator', 'percent']

    counts.sort_by { |key, items| [-items.size, key.to_s] }.each do |key, items|
      csv << [
        key,
        items.size,
        rows.size,
        (items.size * 100.0 / rows.size).round(2)
      ]
    end
  end
end

write_counts(
  "#{OUTPUT}/relevance_summary.csv",
  reviewed,
  'relevance'
)

write_counts(
  "#{OUTPUT}/evidence_summary.csv",
  eligible,
  'evidence_type'
)

code_counts = Hash.new(0)
code_evidence = Hash.new(0)
theme_counts = Hash.new(0)

eligible.each do |row|
  codes = row['reference_codes'].to_s
             .split(';').map(&:strip)
             .reject(&:empty?).uniq

  codes.each do |code|
    code_counts[code] += 1
    code_evidence[[code, row['evidence_type']]] += 1
  end

  themes = row['emergent_theme'].to_s
              .split(';').map(&:strip)
              .reject(&:empty?).uniq

  themes.each { |theme| theme_counts[theme] += 1 }
end

CSV.open("#{OUTPUT}/reference_code_counts.csv", 'w') do |csv|
  csv << %w[code_id code_name count]

  code_counts.sort_by { |code, n| [-n, code] }.each do |code, n|
    csv << [code, codebook.fetch(code), n]
  end
end

CSV.open("#{OUTPUT}/codes_by_evidence.csv", 'w') do |csv|
  csv << %w[code_id evidence_type count]

  code_evidence.sort.each do |key, n|
    csv << key + [n]
  end
end

CSV.open("#{OUTPUT}/emergent_theme_counts.csv", 'w') do |csv|
  csv << %w[theme count]

  theme_counts.sort_by { |theme, n| [-n, theme] }.each do |theme, n|
    csv << [theme, n]
  end
end

summary = [
  "Total reviewed units: #{reviewed.size}",
  "Eligible units: #{eligible.size}",
  "Non-eligible units: #{reviewed.size - eligible.size}",
  "Changed coding decisions: #{changed}",
  "Unchanged coding decisions: #{reviewed.size - changed}",
  "Reference code assignments: #{code_counts.values.sum}",
  "Distinct reference codes: #{code_counts.size}",
  "Distinct emergent themes: #{theme_counts.size}",
  "Independent inter-rater reliability: NOT ASSESSED"
]

File.write(
  "#{OUTPUT}/pilot_summary.txt",
  summary.join("\n") + "\n"
)

puts 'PASS: Original responses preserved'
puts 'PASS: All pilot decisions reviewed'
puts 'PASS: All reference codes valid'
puts
puts summary
puts
puts '=== PILOT ANALYSIS COMPLETED ==='
