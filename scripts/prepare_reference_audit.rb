require 'csv'
require 'digest'
require 'fileutils'

source = 'results/qualitative/baseline_v1/combined_reviewed.csv'
output = 'replication/analysis/audit/reference_audit_queue.csv'

abort 'Source file not found' unless File.exist?(source)
abort 'Audit queue already exists' if File.exist?(output)

rows = CSV.read(
  source,
  headers: true,
  encoding: 'bom|utf-8'
)

abort 'Expected 338 units' unless rows.size == 338

ids = rows.map { |r| r['unit_id'] }

abort 'Duplicate unit IDs' unless ids.uniq.size == 338

eligible = rows.select do |r|
  r['status'] == 'REVIEWED' &&
    %w[RELEVANT PARTIAL].include?(r['relevance'])
end

abort 'Expected 317 eligible units' unless eligible.size == 317

codebook = {}

Dir.glob('replication/codebook/*_codebook.csv').each do |path|
  CSV.read(
    path,
    headers: true,
    encoding: 'bom|utf-8'
  ).each do |row|
    codebook[row['code_id']] = row.to_h
  end
end

abort 'Expected 33 reference codes' unless codebook.size == 33

queue = []

eligible.each do |row|
  codes = row['reference_codes'].to_s
             .split(';')
             .map(&:strip)
             .reject(&:empty?)
             .uniq

  codes.each do |code|
    abort "Invalid code: #{code}" unless codebook.key?(code)

    queue << [
      "#{row['unit_id']}-#{code}",
      row['unit_id'],
      row['question'],
      row['text'],
      row['relevance'],
      row['evidence_type'],
      row['open_code'],
      code,
      row['evidence_quote'],
      row['rationale'],
      row['emergent_theme'],
      '',
      '',
      '',
      '',
      'PENDING'
    ]
  end
end

abort 'Expected 83 assignments' unless queue.size == 83

audit_ids = queue.map(&:first)

abort 'Duplicate audit IDs' unless audit_ids.uniq.size == 83

queue.sort_by! { |r| [r[7], r[1]] }

FileUtils.mkdir_p(File.dirname(output))

CSV.open(output, 'wb') do |csv|
  csv << %w[
    audit_id
    unit_id
    question
    text
    relevance
    evidence_type
    open_code
    original_code
    evidence_quote
    original_rationale
    emergent_theme
    proposed_action
    audit_rationale
    reviewer_decision
    reviewer
    status
  ]

  queue.each { |row| csv << row }
end

puts 'PASS: 338 original units'
puts 'PASS: 317 eligible units'
puts 'PASS: Loaded 33 reference codes'
puts 'PASS: 83 unique audit assignments'
puts 'PASS: No automatic approvals'

puts
puts 'Assignments by reference code:'

queue.group_by { |r| r[7] }.sort.each do |code, items|
  puts "#{code}: #{items.size}"
end

puts
puts "Output: #{output}"
puts "SHA256: #{Digest::SHA256.file(output).hexdigest}"
puts '=== REFERENCE AUDIT PREPARATION COMPLETED ==='
