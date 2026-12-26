require 'csv'
require 'digest'
require 'fileutils'
root=ARGV.fetch(0,'.'); out=ARGV.fetch(1,'results/qualitative/phase07_final')
export=File.directory?(File.join(root,'baseline'))
base=export ? 'baseline' : 'results/qualitative/baseline_v1'
audit=export ? 'audit' : 'replication/analysis/audit'
themes=export ? 'themes' : 'replication/analysis/themes'
read=->(p){CSV.read(File.join(root,p),headers:true,encoding:'bom|utf-8').map(&:to_h)}
check=->(ok,msg){abort msg unless ok}
File.readlines(File.join(root,'logs/qualitative_baseline_sha256.txt')).each do |line|
 hash,path=line.split; check.call(Digest::SHA256.file(File.join(root,base,File.basename(path))).hexdigest==hash,"Hash mismatch #{path}")
end
rows=read.call("#{base}/combined_reviewed.csv"); eligible=rows.select{|r|r['status']=='REVIEWED' && %w[RELEVANT PARTIAL].include?(r['relevance'])}
check.call(rows.size==338 && rows.map{|r|r['unit_id']}.uniq.size==338 && eligible.size==317,'Invalid baseline')
split=->(s){s.to_s.split(';').map(&:strip).reject(&:empty?).uniq}
expected=eligible.flat_map{|r|split.call(r['reference_codes']).map{|c|[r['unit_id'],c]}}.sort
ar=read.call("#{audit}/reference_audit_reviewed.csv"); tr=read.call("#{themes}/theme_mapping_reviewed.csv")
check.call(ar.size==83 && ar.map{|r|[r['unit_id'],r['original_code']]}.sort==expected,'Audit coverage mismatch')
idx=rows.to_h{|r|[r['unit_id'],r]}
ar.each do |r|
 b=idx.fetch(r['unit_id']); check.call(%w[question text relevance evidence_type evidence_quote].all?{|k|r[k]==b[k]} && r['status']=='REVIEWED' && !r['reviewer'].to_s.strip.empty? && %w[KEEP REMOVE UNCERTAIN].include?(r['reviewer_decision']),'Invalid audit row')
end
counts=eligible.flat_map{|r|split.call(r['emergent_theme'])}.tally
check.call(tr.size==48 && tr.map{|r|r['theme']}.sort==counts.keys.sort,'Theme coverage mismatch')
tr.each{|r|check.call(r['baseline_count'].to_i==counts[r['theme']] && r['status']=='REVIEWED' && !r['reviewer'].to_s.strip.empty? && r['reviewer_decision'].to_s.match?(/\AT0[1-8]\z/),'Invalid theme row')}
map=tr.to_h{|r|[r['theme'],r['reviewer_decision']]}
check.call(!File.exist?(out),'Output already exists; choose new directory')
FileUtils.mkdir_p(out)
write=->(name,header,data){CSV.open(File.join(out,name),'wb'){|f|f<<header;data.each{|r|f<<r}}}
scenarios={'Baseline'=>ar,'Inclusive'=>ar.reject{|r|r['reviewer_decision']=='REMOVE'},'Strict'=>ar.select{|r|r['reviewer_decision']=='KEEP'}}
codes=ar.map{|r|r['original_code']}.uniq.sort
write.call('sensitivity.csv',['code',*scenarios.keys],codes.map{|c|[c,*scenarios.values.map{|a|a.count{|r|r['original_code']==c}}]})
write.call('scenario_summary.csv',%w[scenario assignments units respondents],scenarios.map{|n,a|[n,a.size,a.map{|r|r['unit_id']}.uniq.size,a.map{|r|idx[r['unit_id']]['respondent']}.uniq.size]})
write.call('codes_by_evidence.csv',%w[scenario code evidence_type count],scenarios.flat_map{|n,a|a.group_by{|r|[r['original_code'],r['evidence_type']]}.sort.map{|k,v|[n,*k,v.size]}})
groups=(1..8).map{|i|format('T%02d',i)}
write.call('theme_groups.csv',%w[group themes units respondents],groups.map{|g| a=eligible.select{|r|split.call(r['emergent_theme']).any?{|t|map[t]==g}};[g,map.values.count(g),a.size,a.map{|r|r['respondent']}.uniq.size]})
write.call('refined_units.csv',rows.first.keys+%w[inclusive_codes strict_codes theme_groups],rows.map{|r|[ *rows.first.keys.map{|k|r[k]}, *%w[Inclusive Strict].map{|n|scenarios[n].select{|a|a['unit_id']==r['unit_id']}.map{|a|a['original_code']}.sort.join(';')}, (eligible.include?(r) ? split.call(r['emergent_theme']).map{|t|map.fetch(t)}.uniq.sort.join(';') : '')]})
puts 'PASS: 9 baseline hashes, 83 audit assignments, 48 theme mappings'
scenarios.each{|n,a|puts "#{n}: #{a.size}"}; puts "Output: #{out}"
