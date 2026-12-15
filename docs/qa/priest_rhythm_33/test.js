const check=(ok,msg)=>{if(!ok)throw Error(msg)}
check($('frame').textContent==='Кадр 441' && $('pos1').textContent==='Подъём кадила','start')
check(document.documentElement.scrollWidth<=innerWidth,'horizontal overflow')
check(images[4].naturalWidth===576 && images[4].naturalHeight===480,'sheet')
for (let j=0;j<4;j++)check(images[j].naturalWidth===(j<2?1664:1248) && images[j].naturalHeight===(j<2?2048:1536),'tile')
let reviewed=0
for (let n=0;n<2;n++){
  $(n?'two':'one').click()
  for(const kind of ['battle','sheet']){
    $(kind).click()
    for(let k=0;k<32;k++){
      $('bar1').children[k].click()
      check(index===k && $('seek').value===String(k),'position')
      check($('frame').textContent==='Кадр '+(443+k-20),'frame')
      for(let side=0;side<2;side++){
        check($('bar'+side).querySelectorAll('[aria-current=true]').length===1,'cursor')
        check($('pos'+side).textContent.length>0,'pose')
      }
      reviewed++
    }
    $('strike').click()
    check($('pos1').textContent==='Удар' && $('pos0').textContent==='Удар','strike')
    $('prev').click()
    check(index===19 && $('pos1').textContent==='Подъём кадила','reach')
    $('next').click()
    check(index===20,'next')
    $('play').click()
    check(timer!==null,'play')
    $('play').click()
    check(timer===null,'pause')
  }
}
$('one').click()
$('battle').click()
document.body.dataset.result='PASS-'+reviewed
