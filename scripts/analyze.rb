require 'csv'
require 'fileutils'
root=File.expand_path('..',__dir__)
FileUtils.mkdir_p("#{root}/results")
e=CSV.read("#{root}/data/education.csv",headers:true,encoding:"UTF-8"); m=CSV.read("#{root}/data/mobile.csv",headers:true,encoding:"UTF-8")
abort 'Unexpected counts or duplicate IDs' unless [[e,398],[m,137]].all?{|t,n| t.size==n && t['id'].uniq.size==n}
valid=->(v){!v.to_s.strip.empty?}
CSV.open("#{root}/results/education_summary.csv",'w') do |out|
 out << %w[group question option count answered percent]
 {'all'=>e.each.to_a,'developer'=>e.select{|r|r['q5 | Response']=='Software development – developer, engineer, architect'}}.each do |group,rows|
  %w[q14 q16 q17 q20 q28 q31].each do |q|
   cols=e.headers.select{|h|h.start_with?(q+' | ')}
   answered=rows.select{|r|cols.any?{|c|valid.call(r[c])}}
   counts=Hash.new(0)
   answered.each{|r|cols.each{|c|counts[r[c]]+=1 if valid.call(r[c])}}
   counts.sort_by{|k,v|-v}.each{|k,v|out << [group,q,k,v,answered.size,(100.0*v/answered.size).round(2)]}
  end
  puts "Education #{group}: #{rows.size}"
 end
end
CSV.open("#{root}/results/mobile_summary.csv",'w') do |out|
 out << %w[question response count answered percent]
 %w[q10 q16 q17 q18 q19 q21].each do |q|
  vals=m[q].select{|v|valid.call(v)}; vals.tally.sort_by{|k,v|-v}.each{|k,v|out << [q,k,v,vals.size,(100.0*v/vals.size).round(2)]}
 end
end
n=0
CSV.open("#{root}/results/coding_queue_template.csv",'w') do |out|
 out << %w[unit_id respondent question text open_code axial_code reviewer status]
 m.each do |r|
  %w[q20 q22 q23 q24].each do |q|
   v=r[q].to_s.strip; next if v.empty? || v.match?(/\A(?:n\/?a|none|no|nothing|not applicable|nil|-)\.?\z/i)
   n+=1; out << ["M-#{r['id']}-#{q}",r['id'],q,v,nil,nil,nil,'PENDING']
  end
 end
end
puts "Mobile: #{m.size}; candidate coding units: #{n}"
puts '=== FINAL DATA ANALYSIS COMPLETED ==='
