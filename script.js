const db = supabase.createClient(
  https://defpxggsofgxrnilnrvd.supabase.co
  sb_publishable_r7-PhbA-ukkp8DXCukWxgg_qoMOSx4e
);

const $=(s,root=document)=>root.querySelector(s);
const $$=(s,root=document)=>[...root.querySelectorAll(s)];
$("#year").textContent=new Date().getFullYear();

// Mobile navigation
const toggle=$(".menu-toggle"), nav=$(".nav-links");
toggle.addEventListener("click",()=>{const open=nav.classList.toggle("open");toggle.setAttribute("aria-expanded",String(open));});
$$(".nav-links a").forEach(a=>a.addEventListener("click",()=>{nav.classList.remove("open");toggle.setAttribute("aria-expanded","false");}));

// English / Indonesian language toggle
let language="en";
const langButton=$(".lang-switch");
function setLanguage(next){
  language=next;
  document.documentElement.lang=next;
  $$("[data-en][data-id]").forEach(el=>{el.innerHTML=el.dataset[next];});
  langButton.innerHTML=next==="en"?"<u>EN</u> <span>/</span> ID":"ID <span>/</span> <u>EN</u>";
}
langButton.addEventListener("click",()=>setLanguage(language==="en"?"id":"en"));

// Scroll reveal
const observer=new IntersectionObserver(entries=>entries.forEach(entry=>{
  if(entry.isIntersecting){entry.target.classList.add("visible");observer.unobserve(entry.target);}
}),{threshold:.12});
$$(".reveal").forEach(el=>observer.observe(el));

// Cursor-follow glow
const glow=$(".cursor-glow");
window.addEventListener("pointermove",e=>{glow.style.left=e.clientX+"px";glow.style.top=e.clientY+"px";},{passive:true});

// Subtle image tilt on desktop
$$(".tilt-card").forEach(card=>{
  card.addEventListener("pointermove",e=>{
    if(!matchMedia("(hover:hover) and (pointer:fine)").matches)return;
    const r=card.getBoundingClientRect(),x=(e.clientX-r.left)/r.width-.5,y=(e.clientY-r.top)/r.height-.5;
    card.style.transform=`perspective(900px) rotateY(${x*3}deg) rotateX(${-y*3}deg)`;
  });
  card.addEventListener("pointerleave",()=>card.style.transform="");
});

// Magnetic buttons
$$(".magnetic").forEach(button=>{
  button.addEventListener("pointermove",e=>{
    if(!matchMedia("(hover:hover) and (pointer:fine)").matches)return;
    const r=button.getBoundingClientRect(),x=e.clientX-r.left-r.width/2,y=e.clientY-r.top-r.height/2;
    button.style.transform=`translate(${x*.08}px,${y*.12}px)`;
  });
  button.addEventListener("pointerleave",()=>button.style.transform="");
});

// Menu image lightbox
const lightbox=$(".lightbox"), lightboxImage=$(".lightbox img");
function closeLightbox(){lightbox.classList.remove("open");lightbox.setAttribute("aria-hidden","true");document.body.style.overflow="";}
$$(".menu-card").forEach(card=>card.addEventListener("click",()=>{
  lightboxImage.src=card.dataset.image;lightbox.classList.add("open");lightbox.setAttribute("aria-hidden","false");document.body.style.overflow="hidden";
}));
$(".lightbox-close").addEventListener("click",closeLightbox);
lightbox.addEventListener("click",e=>{if(e.target===lightbox)closeLightbox();});
document.addEventListener("keydown",e=>{if(e.key==="Escape")closeLightbox();});


// Welcome popup: closes with the X, the CTA, backdrop click, or Escape.
const welcomeModal=$('.welcome-modal');
function closeWelcome(){
  if(!welcomeModal)return;
  welcomeModal.classList.add('is-closed');
  welcomeModal.setAttribute('aria-hidden','true');
  document.body.style.overflow='';
}
if(welcomeModal){
  document.body.style.overflow='hidden';
  $('.welcome-close').addEventListener('click',closeWelcome);
  $('.welcome-cta').addEventListener('click',closeWelcome);
  welcomeModal.addEventListener('click',e=>{if(e.target===welcomeModal)closeWelcome();});
  document.addEventListener('keydown',e=>{if(e.key==='Escape')closeWelcome();});
}
