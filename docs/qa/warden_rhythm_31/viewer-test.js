function check(cond){if(!cond)throw Error('На шаге '+[attack,idx,innerWidth].join(' / '))}
let frames=0
for(let i=0;i<11;i++){
 await choose(i);check(attack===i&&images.every(a=>a.width===1920&&a.height===1260))
 check(document.documentElement.scrollWidth<=innerWidth+1)
 for(let k=0;k<42;k++){
  $('bar1').children[k].click()
  check(idx===k&&Number($('seek').value)===k&&$('pose0').textContent.length>0&&$('pose1').textContent.length>0)
  frames++
 }
 $('contact').click();check(idx===26&&$('pose1').textContent===(i===10?'Последняя сделка':'Удар')&&$('pose0').textContent===$('pose1').textContent)
 $('prev').click();check(idx===25);$('next').click();check(idx===26);$('run').click();check(playing);$('run').click();check(!playing)
}
await choose(0)
document.documentElement.dataset.test='PASS-'+innerWidth+'-'+frames
if(parent!==window)parent.document.documentElement.dataset.test=document.documentElement.dataset.test
