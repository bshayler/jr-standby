// live clock in the hero mock
(function(){
  var el=document.getElementById('clock'); if(!el) return;
  function tick(){var d=new Date();var h=d.getHours(),m=d.getMinutes();var ap=h>=12?'PM':'AM';h=h%12||12;
    el.innerHTML=h+':'+String(m).padStart(2,'0')+'<small>'+ap+'</small>';
    var dt=document.getElementById('date'); if(dt) dt.textContent=d.toLocaleDateString(undefined,{weekday:'short',month:'short',day:'numeric'});}
  tick(); setInterval(tick,10000);
})();
// lines list
(function(){
  var box=document.getElementById('chips'); if(!box) return;
  fetch('lines-lite.json').then(function(r){return r.json()}).then(function(L){
    var cos=['All'].concat(L.map(function(l){return l.c}).filter(function(c,i,a){return a.indexOf(c)===i}));
    var f=document.getElementById('filters'),cur='All';
    function draw(){
      box.innerHTML='';
      L.filter(function(l){return cur==='All'||l.c===cur}).forEach(function(l){
        var d=document.createElement('div');d.className='chip';
        d.innerHTML='<b style="background:'+l.k+'">'+l.ch+'</b>'+l.n+' <small>'+l.s+'</small>';box.appendChild(d)});
      f.querySelectorAll('button').forEach(function(b){b.setAttribute('aria-pressed',b.dataset.c===cur)});
    }
    cos.forEach(function(c){var b=document.createElement('button');b.textContent=c;b.dataset.c=c;b.onclick=function(){cur=c;draw()};f.appendChild(b)});
    draw();
  });
})();
