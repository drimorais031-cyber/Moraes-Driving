(() => {
  const dictionaries = {
    pt: {
      button:"ENGLISH", lap:"VOLTA", time:"TEMPO", speed:"KM/H",
      eyebrow:"SIMULADOR DE CORRIDA 3D",
      description:"Escolha seu carro. Cada modelo tem potência, velocidade final e comportamento próprios.",
      model:"MODELO DO CARRO", power:"POTÊNCIA", max:"VELOCIDADE MÁX.", grip:"TRAÇÃO / CURVAS",
      start:"LIGAR MOTOR E CORRER",
      hint:"CELULAR: segure ACELERAR e use ◀ ▶ para virar. Freio reduz a velocidade.\nPC: W / ↑ acelera, S / ↓ freia, A / D ou ← / → vira.",
      pause:"Ⅱ PAUSAR", paused:"CORRIDA PAUSADA", boxes:"BOXES", resume:"VOLTAR À PISTA",
      menu:"VOLTAR AO MENU INICIAL", esc:"Pressione P para pausar ou continuar.",
      finish:"FIM DE CORRIDA", win:"VOCÊ VENCEU!", race:"LARGADA • MORAES DRIVING",
      brake:"FREIO", handbrake:"FREIO DE MÃO", gas:"ACELERAR ▲",
      cars:["Chevrolet Onix 1.4 LT","Volkswagen Golf GTI","Mitsubishi Lancer Evolution X","Porsche 911 Carrera"]
    },
    en: {
      button:"PORTUGUÊS", lap:"LAP", time:"TIME", speed:"KM/H",
      eyebrow:"3D RACING SIMULATOR",
      description:"Choose your car. Each model has its own power, top speed and handling.",
      model:"CAR MODEL", power:"POWER", max:"TOP SPEED", grip:"TRACTION / HANDLING",
      start:"START ENGINE & RACE",
      hint:"MOBILE: hold ACCELERATE and use ◀ ▶ to steer. Brake to slow down.\nPC: W / ↑ accelerate, S / ↓ brake, A / D or ← / → steer.",
      pause:"Ⅱ PAUSE", paused:"RACE PAUSED", boxes:"PIT STOP", resume:"RESUME RACE",
      menu:"BACK TO MAIN MENU", esc:"Press P to pause or resume.",
      finish:"RACE FINISHED", win:"YOU WIN!", race:"START • MORAES DRIVING",
      brake:"BRAKE", handbrake:"HANDBRAKE", gas:"ACCELERATE ▲",
      cars:["Chevrolet Onix 1.4 LT","Volkswagen Golf GTI","Mitsubishi Lancer Evolution X","Porsche 911 Carrera"]
    }
  };
  let language = (navigator.language || "pt").toLowerCase().startsWith("en") ? "en" : "pt";
  const $ = id => document.getElementById(id);
  const apply = () => {
    const t = dictionaries[language];
    document.documentElement.lang = language === "en" ? "en" : "pt-BR";
    const set = (selector, value) => { const node=document.querySelector(selector); if(node) node.textContent=value; };
    set("#hud .stats .box:first-child small",t.lap);
    set("#hud .stats .box:last-child small",t.time);
    set("#speedbox small",t.speed);
    set("#start .eyebrow",t.eyebrow);
    set("#start .panel>p",t.description);
    set(".car-picker label",t.model);
    document.querySelectorAll(".car-specs small").forEach((n,i)=>n.textContent=[t.power,t.max,t.grip][i]);
    if($("carSelect")) [...$("carSelect").options].forEach((o,i)=>o.textContent=t.cars[i]||o.textContent);
    set("#play",t.start);
    set("#start .hint",t.hint);
    set("#pauseBtn",t.pause);
    set("#pause .eyebrow",t.paused);
    set("#pause h1",t.boxes);
    set("#resume",t.resume);
    set("#returnMenu",t.menu);
    set("#pause .hint",t.esc);
    set("#finish .eyebrow",t.finish);
    set("#finishTitle",t.finish);
    set("#finishMenu",t.menu);
    set("#raceSignal strong",t.race);
    set('[data-k="brake"]',t.brake);
    set('[data-k="handbrake"]',t.handbrake);
    set('[data-k="gas"]',t.gas);
    const btn=$("mdLanguageButton"); if(btn) btn.textContent=t.button;
  };
  window.mdApplyPlatformLocale = locale => {
    const value = String(locale || "").toLowerCase();
    language = value.startsWith("pt") ? "pt" : "en";
    window.mdLanguage = language;
    apply();
  };
  window.mdLanguage = language;
  window.mdTranslate = key => dictionaries[language][key] || key;
  const button=document.createElement("button");
  button.id="mdLanguageButton";
  button.type="button";
  button.textContent=dictionaries[language].button;
  Object.assign(button.style,{position:"absolute",top:"12px",right:"12px",zIndex:"5",padding:"8px 11px",border:"1px solid #ffffff55",borderRadius:"9px",background:"#0b1c2a",color:"#fff",fontWeight:"900",fontSize:"11px"});
  const panel=document.querySelector("#start .panel");
  if(panel) panel.prepend(button);
  button.addEventListener("click",()=>{language=language==="pt"?"en":"pt";window.mdLanguage=language;apply();});
  apply();
})();