// Writes the storyboard frames as SVG. Run: node export_storyboard.js
const fs=require('fs');global.TYPE=JSON.parse(fs.readFileSync('letterforms.json'));const {scene}=require('./fall.js')
const F=[[0],[.6],[1.2],[1.8],[2.4],[3],[3.9],[6.9],[6.9,.35],[6.9,.7],[6.9,1.3]]
F.forEach(([t,s=null],i)=>fs.writeFileSync(`storyboard/${String(i+1).padStart(2,'0')}.svg`,`<svg xmlns="http://www.w3.org/2000/svg" width="320" height="431" viewBox="-190 -372 423 570">${scene(t,s,`s${i}_`)}</svg>`))
const {chair,path}=require('./fall.js');let h='';chair((P,c)=>h+=`<path d="${path(P)}" fill="${c}"/>`,68,103,1)
fs.writeFileSync('storyboard/chair.svg',`<svg xmlns="http://www.w3.org/2000/svg" width="136" height="148" viewBox="0 0 136 148"><rect y="100" width="136" height="48" fill="#DCE2E9"/>${h}</svg>`)
