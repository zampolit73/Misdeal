function checkViewer(){
 let total=0,frames=0
 function check(x){if(!x)throw Error("View test "+[role,row,frame,pos,total,frames,innerWidth].join("/"))}
 function fits(){check(document.documentElement.scrollWidth<=innerWidth+1)}
 check(images.length===49&&images.slice(0,48).every(v=>v.width===576&&v.height===480))
 for(let i=0;i<24;i++){
   choose(i,false);fits()
   check(frame===roster[i].contact&&$('fight').hidden===Boolean(i))
   for(let j=0;j<5;j++){
     $('tabs').children[j].click();check($('cells').children.length===count[j])
     for(let f=0;f<count[j];f++){
       $('cells').children[f].click();check(frame===f&&row===j)
       const l=$('left').toDataURL(),r=$('right').toDataURL()
       check((l!==r)===(j===1||j===2))
       total++
     }
   }
 }
 choose(0,false);check(new Set(tracks.map(t=>t.phase)).size===2)
 for(let i=0;i<tracks.length;i++){
   $('hits').value=i;hit(false);check(frame===3&&row===2)
   $('replay').click();check(playing&&pos===0);$('play').click();check(!playing)
   const t=tracks[i]
   for(let j=0;j<t.seq.length;j++){tracked(t,j);check(t.states[j]===row&&frame===t.seq[j]&&frame<count[row]);frames++}
 }
 for(let i=0;i<3;i++){$('bg').selectedIndex=i;paint()}
 $('bg').selectedIndex=0;$('hits').value=tracks.findIndex(t=>t.impact===951)
 choose(0,false);$('next').click();check(frame===4);$('prev').click();check(frame===3)
 $('play').click();check(playing);stop();choose(0,false);fits()
 document.documentElement.dataset.result=['PASS',innerWidth,total,tracks.length,frames].join('-')
}
checkViewer()
if(parent!==window)parent.document.documentElement.dataset.result=document.documentElement.dataset.result
