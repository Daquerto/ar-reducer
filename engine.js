(function(root){
'use strict';
const steps=[
 {tool:'wrench', action:'tap', hint:'Ключ: открутите четыре болта.'},
 {tool:'hand', action:'drag', hint:'Рука: перетащите крышку вправо.'},
 {tool:'hand', action:'drag', hint:'Перетащите старую шестерню в лоток.'},
 {tool:'hand', action:'swipe', hint:'Проведите по корпусу для осмотра.'},
 {tool:'hand', action:'drag', hint:'Перетащите новую шестерню в корпус.'},
 {tool:'hand', action:'drag', hint:'Верните крышку на корпус.'},
 {tool:'wrench', action:'tap', hint:'Ключ: закрутите четыре болта.'},
 {tool:'hand', action:'swipe', hint:'Рука: проведите по крышке или корпусу.'}
];
function initial(){return {phase:0, tool:null, bolts:[false,false,false,false],errors:0,started:Date.now(),ended:null};}
function act(s,action,id){
 if(s.phase===steps.length)return {ok:false,done:true,message:'Тренировка завершена.'};
 if(action==='tool'){s.tool=id;return {ok:true,message:steps[s.phase].hint};}
 const fail=message=>{s.errors++;return {ok:false,message};};
 const step=steps[s.phase];
 if(s.tool!==step.tool)return fail('Выберите инструмент: '+(step.tool==='hand'?'рука.':'ключ.'));
 if(action!==step.action)return fail('Нужное действие: '+({tap:'нажатие',drag:'перетаскивание',swipe:'смахивание'}[step.action])+'.');
 const p=s.phase;
 if(p===0||p===6){const n=/^bolt([0-3])$/.exec(id);if(!n)return fail('Выберите крепёжный болт.');const i=+n[1];const target=p===0;if(s.bolts[i]===target)return fail('Этот болт уже обработан.');s.bolts[i]=target;if(s.bolts.every(x=>x===target))s.phase++;}
 else {const wanted={1:'cover',2:'oldGear',3:'housing',4:'newGear',5:'cover',7:'housing'}[p];if(id!==wanted)return fail('Выберите нужную деталь.');s.phase++;}
 if(s.phase===steps.length){s.ended=Date.now();return {ok:true,done:true,message:'Редуктор собран!'};}
 return {ok:true,message:steps[s.phase].hint};
}
const api={steps,initial,act};if(typeof module!=='undefined')module.exports=api;else root.Trainer=api;
})(typeof globalThis!=='undefined'?globalThis:this);
