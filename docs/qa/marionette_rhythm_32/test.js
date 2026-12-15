const check=(ok,msg)=>{if(!ok)throw Error(msg)}
check($('frame').textContent==='Кадр 400' && $('pos1').textContent==='Присед','start')
check(document.documentElement.scrollWidth<=innerWidth,'horizontal overflow')
check(images[4].naturalWidth===576 && images[4].naturalHeight===480,'sheet')
for (let j=0;j<4;j++)check(images[j].naturalWidth===1408 && images[j].naturalHeight===1536,'tile')
let reviewed=0
for (let n=0;n<2;n++){
  $(n?'two':'one').click()
  for(const kind of ['battle','sheet']){
    $(kind).click()
    for(let k=0;k<32;k++){
      $('bar1').children[k].click()
      check(index===k && $('seek').value===String(k),'position')
      check($('frame').textContent==='Кадр '+([279,406][n]+k-20),'frame')
      for(let side=0;side<2;side++){
        check($('bar'+side).querySelectorAll('[aria-current=true]').length===1,'cursor')
        check($('pos'+side).textContent.length>0,'pose')
      }
      reviewed++
    }
    $('strike').click()
    check($('pos1').textContent==='Удар' && $('pos0').textContent==='Удар','strike')
    $('prev').click()
    check(index===19 && $('pos1').textContent==='Бросок','reach')
    $('next').click()
    check(index===20,'next')
    $('play').click()
    check(timer!==null,'play')
    $('play').click()
    check(timer===null,'pause')
  }
}
$('two').click()
$('battle').click()
document.body.dataset.result='PASS-'+reviewed
