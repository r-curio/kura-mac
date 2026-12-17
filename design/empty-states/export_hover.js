// Writes the hover storyboard frames as SVG. Run: node export_hover.js
const fs=require('fs'),HoverBox=new Function('TYPE',fs.readFileSync('fall.js','utf8').replace(/if\(typeof module.*/,'')+fs.readFileSync('hover.js','utf8')+';return HoverBox')(JSON.parse(fs.readFileSync('letterforms.json')))
const b=new HoverBox(),save=(n,v='-190 -275 423 475',w=320,h=359)=>fs.writeFileSync(`storyboard/hover-${n}.svg`,`<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="${v}">${b.draw('h'+n+'_')}</svg>`)
save('rest','-150.4 -257.3 342.5 446.8',343,447);save(1);b.hover(true);b.step(.15);save(2);b.step(.13);save(3);b.step(1.6);save(4);b.hover(false);b.step(.24);save(5);b.step(.16);save(6)
