require 'csv'
mode=ARGV[0]
abort 'Usage: ruby scripts/review_phase07.rb audit|themes' unless %w[audit themes].include?(mode)
base="replication/analysis/#{mode}"
stem=mode=='audit' ? 'reference_audit' : 'theme_mapping'
input="#{base}/#{stem}_proposed.csv"
output="#{base}/#{stem}_reviewed.csv"
rows=CSV.read(File.exist?(output) ? output : input,headers:true,encoding:'bom|utf-8')
original=CSV.read(input,headers:true,encoding:'bom|utf-8')
key=mode=='audit' ? 'audit_id' : 'theme'
abort 'ID mismatch' unless rows.map{|r|r[key]}.sort==original.map{|r|r[key]}.sort && rows.map{|r|r[key]}.uniq.size==rows.size
expected=mode=='audit' ? 83 : 48
abort 'Row count mismatch' unless rows.size==expected
allowed=mode=='audit' ? %w[KEEP REMOVE UNCERTAIN] : (1..8).map{|i|format('T%02d',i)}
field=mode=='audit' ? 'proposed_action' : 'proposed_group'
puts 'Reviewer name:'; name=STDIN.gets.to_s.strip; abort 'Reviewer required' if name.empty?
save=-> { CSV.open(output+'.tmp','wb'){|c|c<<rows.headers;rows.each{|r|c<<r}};File.rename(output+'.tmp',output) }
rows.each_with_index do |r,i|
 next if r['status']=='REVIEWED'
 puts "\n#{i+1}/#{rows.size} #{r[key]}"
 fields=mode=='audit' ? %w[question text evidence_type original_code original_rationale proposed_action audit_rationale] : %w[theme baseline_count proposed_group]
 fields.each{|f|puts "#{f}: #{r[f]}"}
 loop do
  print '1=accept proposal, 2=change, 3=skip, q=save and quit: '
  choice=STDIN.gets.to_s.strip
  if choice=='q' || choice.empty?;save.call;exit;end
  break if choice=='3'
  if choice=='1'; decision=r[field];elsif choice=='2';puts allowed.join(' / ');decision=STDIN.gets.to_s.strip.upcase;else;next;end
  next unless allowed.include?(decision)
  r['reviewer_decision']=decision;r['reviewer']=name;r['status']='REVIEWED';save.call;break
 end
end
save.call
puts "Reviewed: #{rows.count{|r|r['status']=='REVIEWED'}}/#{rows.size}"
puts "Remaining: #{rows.count{|r|r['status']!='REVIEWED'}}"
puts "Output: #{output}"
