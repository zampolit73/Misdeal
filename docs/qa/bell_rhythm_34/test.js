const check=(ok,msg)=>{if(!ok)throw Error(msg)}
check($('frame').textContent==='Кадр 332' && $('pos1').textContent==='Колокол поднят','start')
check(document.documentElement.scrollWidth<=innerWidth,'horizontal overflow')
check(images[10].naturalWidth===576 && images[10].naturalHeight===480,'sheet')
for (let j=0;j<10;j++)check(images[j].naturalWidth===1664 && images[j].naturalHeight===2048,'tile')
let reviewed=0
for (let n=0;n<5;n++){
  $('shot').value=String(n);$('shot').onchange()
  for(const kind of ['battle','sheet']){
    $(kind).click()
    for(let k=0;k<32;k++){
      $('bar1').children[k].click()
      check(index===k && $('seek').value===String(k),'position')
      check($('frame').textContent==='Кадр '+([338,419,433,527,624][n]+k-20),'frame')
      for(let side=0;side<2;side++){
        check($('bar'+side).querySelectorAll('[aria-current=true]').length===1,'cursor')
        check($('pos'+side).textContent.length>0 && $('pos'+side).textContent!=='undefined','pose')
      }
      reviewed++
    }
    $('strike').click()
    check($('pos1').textContent==='Удар' && $('pos0').textContent==='Удар','strike')
    $('prev').click()
    check(index===19 && $('pos1').textContent==='Колокол поднят','reach')
    $('next').click()
    check(index===20,'next')
    $('play').click()
    check(timer!==null,'play')
    $('play').click()
    check(timer===null,'pause')
  }
}
choose(0)
$('battle').click()
document.body.dataset.result='PASS-'+reviewed
