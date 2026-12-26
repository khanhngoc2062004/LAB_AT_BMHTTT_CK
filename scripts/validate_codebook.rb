require 'csv'

expected = {
  'knowledge_codebook.csv' => 12,
  'motivation_codebook.csv' => 12,
  'amotivation_codebook.csv' => 9
}

all_ids = []
all_names = []

expected.each do |file, count|
  path = "replication/codebook/#{file}"

  abort "FAIL: Missing #{file}" unless File.file?(path)

  rows = CSV.read(path, headers: true)

  abort "FAIL: Wrong count in #{file}" unless rows.size == count

  rows.each do |row|
    row.headers.each do |header|
      if row[header].to_s.strip.empty?
        abort "FAIL: Empty #{header} in #{file}"
      end
    end

    all_ids << row['code_id']
    all_names << row['code_name']
  end

  puts "PASS: #{file} - #{rows.size} codes"
end

abort 'FAIL: Duplicate code IDs' unless all_ids.uniq.size == all_ids.size
abort 'FAIL: Duplicate code names' unless all_names.uniq.size == all_names.size

knowledge = CSV.read(
  'replication/codebook/knowledge_codebook.csv',
  headers: true
)

cells = knowledge.group_by do |row|
  [row['initiator'], row['learning_type']]
end

abort 'FAIL: Expected 9 taxonomy cells' unless cells.size == 9

puts 'PASS: All 9 knowledge taxonomy cells represented'
puts 'PASS: No duplicate code IDs'
puts 'PASS: No duplicate code names'
puts "PASS: Total #{all_ids.size} reference codes"
puts '=== CODEBOOK VALIDATION COMPLETED ==='
