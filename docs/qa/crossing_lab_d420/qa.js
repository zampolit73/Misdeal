function check(cond,msg){if(!cond)throw Error(msg)}
function pixels(c){return c.toDataURL()}
async function checkViewer(){
 try{
   check(art.length===10 && art.every((a,i)=>i>=8?a.width===1280&&a.height===720:a.width===576&&a.height===480),"sizes");
   let visited=0,changed=0;
   for(let i=0;i<4;i++){
    who[i].click();
    const base=pixels($('#b'));$('#actual').click();check(base!==pixels($('#b')),'scale');$('#actual').click();check(base===pixels($('#b')),'scale restore');
    const t=samples[i];check(t.seq[t.impact-t.start]===contacts[i],'impact');
    const prev=window.requestAnimationFrame;let pending;
    window.requestAnimationFrame=cb=>{pending=cb;return 0};
    document.getElementById('record').click();
    check(modeReplay&&row===2,'replay mode');
    document.getElementById('speed').value='1';
    for(let k=0;k<t.seq.length;k++){pending(k===0?0:1000*(k+.05)/60);check(frame===t.seq[k]&&liveRow===t.states[k],'replay '+k)}
    document.getElementById('record').click();window.requestAnimationFrame=prev;
    check(!modeReplay&&frame===contacts[i],'replay exit');
    document.getElementById('speed').value='.5';
    for(let j=0;j<5;j++){
      tabs[j].click();
      if(j===2)check(frame===contacts[i],"contact");
      for(let step=0;step<count[j];step++){
        $('#strip').children[step].click();
        check(step===frame&&row===j&&actor===i,"selection");
        let different=pixels($('#a'))!==pixels($('#b'));
        check(different===(j===1||j===2),"compare "+[i,j,step]);
        if(different)changed++;
        visited++;
      }
    }
   }
   check(visited===100&&changed===48,"counts");
   for(let i=0;i<3;i++){
    $('#castPose').selectedIndex=i;$('#castPose').onchange();
    $('#toggleLive').click();let v=pixels($('#group'));$('#toggleV2').click();check((v===pixels($('#group')))===(i===0),"group");
   }
   for(let id of ['mask','flip']){let v=pixels($('#group'));$('#'+id).click();check(pixels($('#group'))!==v,id);$('#'+id).click()}
   who[2].click();tabs[2].click();
   $('#play').click();check(playing,"start");$('#play').click();check(!playing,"stop");
   $('#back').click();$('#next').click();check(frame===contacts[2],"step");
   check(document.documentElement.scrollWidth<=innerWidth,"width "+innerWidth+" vs "+document.documentElement.scrollWidth);
   document.documentElement.setAttribute("data-result","PASS-"+innerWidth+"-"+visited+"-"+changed)
 }catch(e){document.documentElement.setAttribute("data-result","FAIL-"+e.message)}
}
