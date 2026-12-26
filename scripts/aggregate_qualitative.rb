require 'csv'
require 'digest'
require 'fileutils'
root = ARGV.fetch(0, '.')
archive = File.exist?(File.join(root,'coding_decisions.csv'))
a = archive ? root : File.join(root,'replication/analysis')
c = archive ? File.join(root,'codebook') : File.join(root,'replication/codebook')
out = ARGV.fetch(1, File.join(root,'results/qualitative/combined'))
def read(p); CSV.read(p, headers: true, encoding: 'bom|utf-8'); end
def tokens(s); s.to_s.split(';').map(&:strip).reject(&:empty?).uniq; end
source = read(File.join(a,'coding_decisions.csv'))
orig = source.to_h { |r| [r['unit_id'],r] }
abort 'Invalid original queue' unless source.size == 338 && orig.size == 338
codes = Dir.glob(File.join(c,'*_codebook.csv')).flat_map { |p| read(p).map { |r| [r['code_id'],r['code_name']] } }.to_h
abort 'Invalid codebook' unless codes.size == 33
manifest = read(File.join(a,'batches/manifest.csv'))
groups = [['pilot',File.join(a,'pilot/pilot_decisions_reviewed.csv'),File.join(a,'pilot/pilot_decisions_proposed.csv'),File.join(a,'pilot/pilot_units.csv'),40]]
(1..6).each do |i|
 b = format('%02d',i); dir = File.join(a,"batches/batch_#{b}"); u = File.join(dir,'units.csv'); m = manifest.find { |r| r['batch']=="batch_#{b}" }; abort 'Manifest mismatch' unless m && Digest::SHA256.file(u).hexdigest == m['sha256']; groups << ["batch_#{b}",File.join(dir,"batch#{b}_decisions_reviewed.csv"),File.join(dir,"batch#{b}_decisions_proposed.csv"),u,i==6 ? 48 : 50]
end
all=[]; changes=0; fields=%w[relevance evidence_type open_code reference_codes emergent_theme evidence_quote rationale]
groups.each do |g,p,pp,u,n|
 r=read(p); proposal=read(pp); units=read(u); ids=units.map{|x|x['unit_id']}; old=proposal.to_h{|x|[x['unit_id'],x]}; abort "Group mismatch #{g}" unless [r,proposal,units].all?{|t|t.size==n && t.map{|x|x['unit_id']}.sort==ids.sort} && ids.uniq.size==n
 r.each do |x|
 id=x['unit_id']; s=orig.fetch(id); abort "Source mismatch #{id}" unless %w[text question].all?{|k|x[k]==s[k]}; abort "Pending #{id}" unless %w[REVIEWED EXCLUDED].include?(x['status']) && !x['reviewer'].to_s.strip.empty?; abort "Invalid code #{id}" unless (tokens(x['reference_codes'])-codes.keys).empty?; abort "Invalid relevance #{id}" unless %w[RELEVANT PARTIAL IRRELEVANT INSUFFICIENT].include?(x['relevance']); abort "Invalid evidence type #{id}" unless %w[EXPERIENCE ADVICE PERCEPTION BARRIER MIXED UNCLEAR].include?(x['evidence_type']); abort "Invalid evidence #{id}" if x['status']=='REVIEWED' && (x['evidence_quote'].to_s.empty? || !s['text'].include?(x['evidence_quote']) || x['rationale'].to_s.strip.empty?); changes+=1 if fields.any?{|k|x[k].to_s!=old.fetch(id)[k].to_s}; all << x.to_h.merge('group'=>g,'respondent'=>s['respondent'])
 end
end
abort 'Global ID mismatch' unless all.map{|x|x['unit_id']}.sort==orig.keys.sort
eligible=all.select{|x|x['status']=='REVIEWED' && %w[RELEVANT PARTIAL].include?(x['relevance'])}
FileUtils.mkdir_p(out)
def write(out,name,headers,rows); CSV.open(File.join(out,name),'w'){|f|f<<headers;rows.each{|r|f<<r}};end
h=all.first.keys; write(out,'combined_reviewed.csv',h,all.map{|r|h.map{|k|r[k]}})
%w[relevance status evidence_type question].each{|k|write(out,"#{k}_summary.csv",[k,'count'],all.group_by{|r|r[k]}.map{|v,rs|[v,rs.size]})}
counts=Hash.new(0); by=Hash.new(0); themes=Hash.new(0); people=Hash.new{|h,k|h[k]=[]}
eligible.each{|r|tokens(r['reference_codes']).each{|k|counts[k]+=1;by[[k,r['evidence_type']]]+=1;people[k]<<r['respondent']};tokens(r['emergent_theme']).each{|t|themes[t]+=1}}
write(out,'reference_code_counts.csv',%w[code_id code_name units respondents],codes.keys.sort.map{|k|[k,codes[k],counts[k],people[k].uniq.size]})
write(out,'codes_by_evidence.csv',%w[code_id evidence_type count],by.sort.map{|k,v|k+[v]})
write(out,'emergent_theme_counts.csv',%w[theme count],themes.sort_by{|k,v|[-v,k]})
write(out,'eligible_evidence_summary.csv',%w[evidence_type count],eligible.group_by{|r|r['evidence_type']}.map{|k,v|[k,v.size]})
puts "PASS: #{all.size} unique original units; all review statuses resolved"
puts "Eligible: #{eligible.size}; non-eligible: #{all.size-eligible.size}; changed decisions: #{changes}"
puts "Reference assignments: #{counts.values.sum}; distinct codes: #{counts.size}; themes: #{themes.size}; respondents with eligible units: #{eligible.map{|r|r['respondent']}.uniq.size}"
puts 'Independent inter-rater reliability: NOT ASSESSED'
