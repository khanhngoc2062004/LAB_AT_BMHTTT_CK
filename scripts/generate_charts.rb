require 'csv'
require 'cgi'
require 'fileutils'
root, out = ARGV
abort 'Usage: ruby generate_charts.rb PROJECT OUTPUT' unless root && out
abort 'Output exists; choose a new directory' if File.exist?(out)
archive = File.directory?(File.join(root,'quantitative'))
q = File.join(root, archive ? 'quantitative' : 'results/phase1')
b = File.join(root, archive ? 'baseline' : 'results/qualitative/baseline_v1')
f = archive ? ENV.fetch('PHASE07_RESULTS') : File.join(root,'results/qualitative/phase07_final')
def read(dir,name); CSV.read(File.join(dir,name+'.csv'),headers:true,encoding:'bom|utf-8'); end
ed=read(q,'education_summary'); mo=read(q,'mobile_summary'); rel=read(b,'relevance_summary'); sc=read(f,'scenario_summary'); se=read(f,'sensitivity'); ev=read(f,'codes_by_evidence'); th=read(f,'theme_groups')
abort 'Unexpected totals' unless rel.sum{|r|r['count'].to_i}==338 && sc.map{|r|r['assignments'].to_i}==[83,80,51] && th.size==8
FileUtils.mkdir_p(out)
COLORS=%w[#25638b #45968a #b87b39 #75849a #805c98]
def chart(out,id,title,note,labels,series,max=nil,percent=false)
  max ||= series.flat_map{|_,v|v}.max
  max=1 if max==0
  w=1500; left=680; plot=650; top=110; step=series.size*24+20; h=top+labels.size*step+100
  esc=->(s){CGI.escapeHTML(s.to_s)}
  s=[%Q(<svg xmlns="http://www.w3.org/2000/svg" width="#{w}" height="#{h}" viewBox="0 0 #{w} #{h}"><rect width="100%" height="100%" fill="white"/><g font-family="Arial, sans-serif" fill="#172b40">)]
  s << %Q(<text x="30" y="40" font-size="26" font-weight="bold">#{esc.call(title)}</text><text x="30" y="70" font-size="16">#{esc.call(note)}</text>)
  labels.each_with_index do |label,i|
    y=top+i*step
    s << %Q(<text x="30" y="#{y+17}" font-size="15">#{esc.call(label)}</text>)
    series.each_with_index do |(_,values),j|
      v=values[i]; yy=y+j*24; bw=plot*v.to_f/max
      s << %Q(<rect x="#{left}" y="#{yy}" width="#{bw}" height="18" rx="3" fill="#{COLORS[j]}"/><text x="#{left+bw+8}" y="#{yy+15}" font-size="15">#{v}#{percent ? '%' : ''}</text>)
    end
  end
  x=30; series.each_with_index do |(name,_),j|
    s << %Q(<rect x="#{x}" y="#{h-42}" width="16" height="16" fill="#{COLORS[j]}"/><text x="#{x+23}" y="#{h-28}" font-size="15">#{esc.call(name)}</text>); x+=name.length*9+60
  end
  File.write(File.join(out,id+'.svg'),s.join+ '</g></svg>')
end
chart(out,'01_samples','Survey sample sizes','Education developer subgroup is included in Education all; Mobile is a separate survey.', ['Education all','Education developer subgroup','Mobile'],[['Respondents',[398,199,137]]])
%w[q17 q28 q31].each_with_index do |question,i|
 rows=ed.select{|r|r['group']=='developer' && r['question']==question}; abort 'Missing education rows' if rows.empty?
 chart(out,format('%02d_education_%s',i+2,question),"Education #{question.upcase}: #{['Learning sources','Security challenges','Training barriers'][i]}","Developer subgroup; answered N=#{rows.first['answered']}; multiple selections.",rows.map{|r|r['option']},[['Percent',rows.map{|r|r['percent'].to_f}]],100,true)
end
%w[q10 q21].zip(%w[05_mobile_importance 07_mobile_material]).each do |question,id|
 rows=mo.select{|r|r['question']==question}; chart(out,id,"Mobile #{question.upcase}: #{question=='q10' ? 'Security importance' : 'Adequacy of learning material'}",'N=137 respondents',rows.map{|r|r['response']},[['Percent',rows.map{|r|r['percent'].to_f}]],100,true)
end
qs=%w[q16 q17 q18 q19]; levels=['Never','Rarely','Sometimes','Often','Almost always']; chart(out,'06_stack_overflow','Mobile: Stack Overflow security activities','N=137 per question; Q17 is finding helpful information.', ['Q16 Use for help','Q17 Find helpful information','Q18 Ask questions','Q19 Answer questions'],levels.map{|l|[l,qs.map{|qq|mo.find{|r|r['question']==qq && r['response']==l}.fetch('percent').to_f}]},100,true)
chart(out,'08_relevance','Qualitative response relevance','338 candidate units; 317 eligible.',rel.map{|r|r['relevance']},[['Units',rel.map{|r|r['count'].to_i}]])
chart(out,'09_scenarios','Sensitivity analysis','Assignments, not respondents.',sc.map{|r|r['scenario']},[['Assignments',sc.map{|r|r['assignments'].to_i}]])
chart(out,'10_codes','Reference codes across scenarios','Thematic assignments, not prevalence or SDT measurement.',se.map{|r|r['code']},%w[Baseline Inclusive Strict].map{|k|[k,se.map{|r|r[k].to_i}]})
codes=se.select{|r|r['Strict'].to_i>0}.map{|r|r['code']}; types=%w[EXPERIENCE ADVICE BARRIER PERCEPTION MIXED]; chart(out,'11_evidence','Strict reference codes by evidence type','Advice is not observed behavior; thematic matches only.',codes,types.map{|t|[t,codes.map{|c|ev.select{|r|r['scenario']=='Strict' && r['code']==c && r['evidence_type']==t}.sum{|r|r['count'].to_i}}]})
chart(out,'12_themes','Normalized themes','Unique units and respondents within each group; groups may overlap.',th.map{|r|r['group']},%w[units respondents].map{|k|[k,th.map{|r|r[k].to_i}]})
puts "PASS: #{Dir.glob(File.join(out,'*.svg')).size} SVG charts generated in #{out}"
