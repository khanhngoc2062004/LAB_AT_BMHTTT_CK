require 'csv'

batch = ARGV[0]

abort 'Usage: ruby scripts/review_batch.rb 01' unless
  %w[01 02 03 04 05 06].include?(batch)

BASE = "replication/analysis/batches/batch_#{batch}"
INPUT = "#{BASE}/batch#{batch}_decisions_proposed.csv"
OUTPUT = "#{BASE}/batch#{batch}_decisions_reviewed.csv"

abort "Missing proposal: #{INPUT}" unless File.exist?(INPUT)

unless File.exist?(OUTPUT)
  abort 'Proposal validation failed' unless
    system('ruby', 'scripts/validate_batch.rb', batch)
end

puts "=== HUMAN REVIEW: BATCH #{batch} ==="

rows = CSV.read(
  File.exist?(OUTPUT) ? OUTPUT : INPUT,
  headers: true,
  encoding: 'bom|utf-8'
)

codes = Dir.glob(
  'replication/codebook/*_codebook.csv'
).flat_map do |path|
  CSV.read(path, headers: true)
end

valid_ids = codes.map { |r| r['code_id'] }

def ask(message)
  print "#{message}: "
  STDIN.gets&.strip || 'q'
end

def save_rows(rows, path)
  temp = "#{path}.tmp"

  CSV.open(temp, 'w') do |csv|
    csv << rows.headers
    rows.each { |row| csv << row.fields }
  end

  File.rename(temp, path)
end

reviewer = ask('Reviewer name')
abort 'Reviewer required' if reviewer.empty? || reviewer == 'q'

rows.each_with_index do |row, index|
  next if %w[REVIEWED EXCLUDED].include?(row['status'])

  puts
  puts '=' * 70
  puts "Sample #{index + 1}/#{rows.size}"
  puts "ID: #{row['unit_id']}"
  puts "Question: #{row['question']}"
  puts
  puts "Response: #{row['text']}"
  puts
  puts "Relevance: #{row['relevance']}"
  puts "Evidence type: #{row['evidence_type']}"
  puts "Open code: #{row['open_code']}"
  puts "Reference codes: #{row['reference_codes']}"
  puts "Emergent theme: #{row['emergent_theme']}"
  puts "Evidence: #{row['evidence_quote']}"
  puts "Rationale: #{row['rationale']}"
  puts
  puts '1. Approve'
  puts '2. Edit'
  puts '3. Review later'
  puts '4. Exclude'
  puts 'q. Save and exit'

  loop do
    choice = ask('Choice')

    case choice
    when '1'
      row['reviewer'] = reviewer
      row['status'] = 'REVIEWED'
      break

    when '2'
      puts
      codes.each do |code|
        puts "#{code['code_id']}: #{code['code_name']}"
      end

      fields = %w[
        relevance evidence_type open_code
        reference_codes emergent_theme
        evidence_quote rationale
      ]

      edited = {}

      fields.each do |field|
        puts "Current #{field}: #{row[field]}"
        value = ask('New value (Enter=keep, -=clear)')

        edited[field] =
          if value.empty?
            row[field]
          elsif value == '-'
            ''
          else
            value
          end
      end

      invalid = edited['reference_codes'].to_s
                .split(';').map(&:strip) - valid_ids

      unless invalid.empty?
        puts "Invalid codes: #{invalid.join(', ')}"
        next
      end

      relevance_values = %w[
        RELEVANT PARTIAL IRRELEVANT INSUFFICIENT
      ]

      evidence_values = %w[
        EXPERIENCE ADVICE PERCEPTION BARRIER MIXED UNCLEAR
      ]

      unless relevance_values.include?(edited['relevance'])
        puts 'Invalid relevance'
        next
      end

      unless evidence_values.include?(edited['evidence_type'])
        puts 'Invalid evidence type'
        next
      end

      quote = edited['evidence_quote'].to_s

      if quote.empty? || !row['text'].include?(quote)
        puts 'Evidence must match original response'
        next
      end

      if edited['rationale'].to_s.strip.empty?
        puts 'Rationale is required'
        next
      end

      edited.each { |field, value| row[field] = value }

      row['reviewer'] = reviewer
      row['status'] = 'REVIEWED'
      break

    when '3'
      row['status'] = 'NEEDS_REVIEW'
      break

    when '4'
      reason = ask('Exclusion reason')

      if reason.empty?
        puts 'Exclusion reason required'
        next
      end

      row['reference_codes'] = ''
      row['rationale'] = reason
      row['reviewer'] = reviewer
      row['status'] = 'EXCLUDED'
      break

    when 'q'
      save_rows(rows, OUTPUT)
      puts 'Progress saved.'
      exit

    else
      puts 'Invalid choice.'
    end
  end

  save_rows(rows, OUTPUT)
end

puts
puts '=== REVIEW SUMMARY ==='

rows.group_by { |r| r['status'] }.each do |status, items|
  puts "#{status}: #{items.size}"
end

puts "Saved: #{OUTPUT}"
