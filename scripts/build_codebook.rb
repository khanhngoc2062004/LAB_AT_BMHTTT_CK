require 'csv'
require 'fileutils'

SOURCE = 'replication/source/latex'
OUTPUT = 'replication/codebook'

FileUtils.mkdir_p(OUTPUT)

knowledge = [
  ['K01', 'Employer', 'Formal',
   'Attending mandatory training'],
  ['K02', 'Employer', 'Semi-formal',
   'Receiving in-context support'],
  ['K03', 'Employer', 'Semi-formal',
   'Using CR as a learning tool'],
  ['K04', 'Employer', 'Informal',
   'Participating in mediated social contact opportunities'],
  ['K05', 'Employer & Developer', 'Formal',
   'Attending employer-sponsored talks'],
  ['K06', 'Employer & Developer', 'Formal',
   'Referring to optional material'],
  ['K07', 'Employer & Developer', 'Semi-formal',
   'Attending conferences'],
  ['K08', 'Employer & Developer', 'Informal',
   'Collaborating in the workplace'],
  ['K09', 'Developer', 'Formal',
   'Taking courses'],
  ['K10', 'Developer', 'Semi-formal',
   'Searching online'],
  ['K11', 'Developer', 'Semi-formal',
   'Reading information and discussion websites'],
  ['K12', 'Developer', 'Informal',
   'Seeking help']
]

CSV.open("#{OUTPUT}/knowledge_codebook.csv", 'w') do |csv|
  csv << %w[code_id initiator learning_type code_name source]
  knowledge.each do |row|
    csv << row + ['knowledgeTaxonomyTable.tex']
  end
end

tex = File.read("#{SOURCE}/motivationAmotivationTable.tex")

macros = {}

tex.each_line do |line|
  next if line.lstrip.start_with?('%')

  match = line.match(
    /\\newcommand\{\\([A-Za-z]+)\}\{(.*)\}\s*$/
  )

  macros[match[1]] = match[2] if match
end

motivation_groups = {
  'Intrinsic Motivation' => %w[one],
  'Extrinsic Motivation - Integrated' => %w[two twoTwo],
  'Extrinsic Motivation - Identified' =>
    %w[three threeThree threeFour threeFive],
  'Extrinsic Motivation - Introjected' => %w[four],
  'Extrinsic Motivation - External' =>
    %w[five fiveTwo fiveThree fiveFour]
}

amotivation_groups = {
  'Amotivation - Felt lack of competence' =>
    %w[six sixTwo],
  'Amotivation - Lack of interest, relevance, value' =>
    %w[seven sevenTwo sevenThree sevenFour sevenFive sevenSix],
  'Amotivation - Defiance/Resistance to influence' =>
    %w[eight]
}

def export_codes(path, groups, prefix, macros)
  count = 0

  CSV.open(path, 'w') do |csv|
    csv << %w[code_id category code_name definition source]

    groups.each do |category, keys|
      keys.each do |key|
        name = macros.fetch("#{key}one")
        definition = macros.fetch("#{key}two")
        definition = definition.gsub('\eg', 'e.g.')

        count += 1

        csv << [
          format('%s%02d', prefix, count),
          category,
          name,
          definition,
          'motivationAmotivationTable.tex'
        ]
      end
    end
  end

  count
end

m = export_codes(
  "#{OUTPUT}/motivation_codebook.csv",
  motivation_groups, 'M', macros
)

a = export_codes(
  "#{OUTPUT}/amotivation_codebook.csv",
  amotivation_groups, 'A', macros
)

puts "Knowledge codes: #{knowledge.size}"
puts "Motivation codes: #{m}"
puts "Amotivation codes: #{a}"
puts "Total reference codes: #{knowledge.size + m + a}"
puts "=== CODEBOOK BUILD COMPLETED ==="
