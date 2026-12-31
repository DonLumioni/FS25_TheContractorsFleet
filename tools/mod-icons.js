// Draws the mod icons in the style of the Office icon. Run: node icons.js <output folder>
const fs=require('fs'),path=require('path'),{chromium}=require('playwright');
const G='#1c4131',A='#d8a760',C='#f7ebd6';
const font=fs.readFileSync(path.join(__dirname,'poppins-latin-700-normal.woff2')).toString('base64');
const wheel=(x,y,r,c=A)=>`<circle cx="${x}" cy="${y}" r="${r+10}" fill="${G}"/><circle cx="${x}" cy="${y}" r="${r}" fill="${c}"/><circle cx="${x}" cy="${y}" r="${r*.56}" fill="${G}"/><circle cx="${x}" cy="${y}" r="${r*.23}" fill="${c}"/>`;
// the Office icon's tractor, rear wheel centre at 634,495, ground at 581
const tractor=`<rect x="592" y="312" width="145" height="21" rx="6" fill="${A}"/><path fill="${A}" d="M604 330H626L622 398 599 405Z M707 330H728L748 410 880 422 883 476 740 496V434H708L690 414H727L707 345Z"/><path fill="${A}" d="M604 330H728V348H604Z"/><rect x="818" y="357" width="17" height="70" rx="6" fill="${A}"/>${wheel(634,495,86)}${wheel(838,528,55)}`;
const art={
FURNITURE:`<rect x="120" y="396" width="400" height="26" rx="6" fill="${C}"/><path fill="${C}" d="M142 432H282V581H142Z M476 432H498V581H476Z"/>
 <path stroke="${G}" stroke-width="8" d="M142 482H282M142 532H282"/><g fill="${A}"><rect x="196" y="452" width="32" height="9" rx="4"/><rect x="196" y="502" width="32" height="9" rx="4"/><rect x="196" y="552" width="32" height="9" rx="4"/></g>
 <rect x="296" y="236" width="190" height="122" rx="9" fill="${A}"/><rect x="310" y="250" width="162" height="94" fill="${G}"/><path fill="${C}" d="M326 330V306H346V330Z M358 330V286H378V330Z M390 330V296H410V330Z M422 330V268H442V330Z"/><path fill="${A}" d="M380 358H402V384H436V396H346V384H380Z"/>
 <path fill="none" stroke="${C}" stroke-width="13" stroke-linejoin="round" d="M190 390 168 296 224 232"/><rect x="152" y="382" width="76" height="14" rx="6" fill="${C}"/><path fill="${C}" d="M208 212 266 254 222 292 190 250Z"/>
 <path fill="${A}" d="M622 446V322a42 42 0 0 1 42-42H820a42 42 0 0 1 42 42V446Z"/><path fill="${A}" stroke="${G}" stroke-width="10" d="M650 446H834V506H650Z"/><path fill="${A}" stroke="${G}" stroke-width="10" d="M574 446a40 40 0 0 1 80 0V502H830V446a40 40 0 0 1 80 0V562H574Z"/><path fill="${A}" d="M606 562H632V581H606Z M852 562H878V581H852Z"/>
 <g fill="${G}">${[[690,330],[742,330],[794,330],[716,376],[768,376]].map(([x,y])=>`<circle cx="${x}" cy="${y}" r="7"/>`).join('')}</g>`,
YARD:`<path fill="${C}" d="M110 322 332 170 554 322H520V581H144V322Z"/><rect x="202" y="352" width="260" height="229" fill="${G}"/>${[0,1,2,3].map(i=>`<rect x="218" y="${368+i*34}" width="228" height="22" fill="${A}"/>`).join('')}
 <circle cx="332" cy="262" r="30" fill="${G}"/>
 <path fill="${A}" d="M812 300V226H856V334L902 366H880V581H596V366H574L738 246Z"/>
 <rect x="640" y="396" width="62" height="58" fill="${G}"/><rect x="774" y="396" width="62" height="58" fill="${G}"/><path stroke="${A}" stroke-width="9" d="M671 396V454M640 425H702M805 396V454M774 425H836"/>
 <path fill="${G}" d="M704 581V506a34 34 0 0 1 68 0V581Z"/>`,
FLEET:`<clipPath id="l"><path d="M0 0H470Q500 60 480 130T494 260 476 380 490 700H0Z"/></clipPath><clipPath id="r"><path d="M1024 0H470Q500 60 480 130T494 260 476 380 490 700H1024Z"/></clipPath>
 ${[['l',A],['r',C]].map(([k,c])=>`<g clip-path="url(#${k})" fill="${c}"><rect x="196" y="300" width="640" height="28" rx="5"/><path d="M212 338H820L790 470H242Z"/><rect x="226" y="480" width="580" height="24" rx="4"/></g>`).join('')}
 <path stroke="${G}" stroke-width="9" d="M318 348 325 462M416 348 419 462M612 348 609 462M714 348 707 462"/>
 <path fill="${A}" d="M112 486H240V504H112a9 9 0 0 1 0-18Z"/><rect x="160" y="500" width="14" height="80" fill="${A}"/><rect x="146" y="568" width="42" height="13" fill="${A}"/>
 ${wheel(560,519,62,C)}${wheel(706,519,62,C)}
 <g transform="translate(22 6) rotate(-32 700 150)"><g fill="${C}"><rect x="640" y="132" width="150" height="38" rx="8"/><path d="M742 165H790L812 236H766Z"/><rect x="612" y="140" width="30" height="22" rx="4"/><rect x="676" y="92" width="58" height="34" rx="6"/><rect x="697" y="122" width="16" height="14"/><path d="M712 168H724V200H748V212H712Z"/></g>
 <g fill="${A}">${[[582,151,8],[552,138,8],[552,166,8],[520,124,7],[520,152,8],[520,181,7],[488,112,6],[488,140,7],[488,168,7],[488,197,6]].map(([x,y,r])=>`<circle cx="${x}" cy="${y}" r="${r}"/>`).join('')}</g></g>`,
EQUIPMENT:`<g transform="translate(-104 -94)">${tractor}</g>
 <path fill="${C}" d="M262 487H796L850 520V544H300L262 520Z"/><path fill="${C}" d="M112 512H270V530H112a9 9 0 0 1 0-18Z"/><rect x="196" y="526" width="14" height="50" fill="${C}"/><rect x="182" y="568" width="42" height="13" fill="${C}"/>
 <path fill="${C}" d="M832 512 872 330H892L858 520Z"/><path stroke="${C}" stroke-width="8" d="M812 494 868 420"/>
 ${[576,660,744].map(x=>wheel(x,543,38,C)).join('')}`};
const svg=k=>`<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><style>@font-face{font-family:P;src:url(data:font/woff2;base64,${font})}text{font-family:P;font-weight:700}</style><rect width="1024" height="1024" fill="${G}"/><rect x="42" y="42" width="940" height="940" rx="44" fill="none" stroke="${A}" stroke-width="12"/>${art[k]}<rect x="104" y="581" width="816" height="18" rx="9" fill="${C}"/>
 <text x="512" y="725" font-size="71" text-anchor="middle" fill="${C}" textLength="716">THE CONTRACTORS</text><text x="512" y="${k.length>8?892:905}" font-size="${k.length>8?122:166}" text-anchor="middle" fill="${A}" letter-spacing="${k.length>8?4:14}">${k}</text></svg>`;
(async()=>{const o=process.argv[2],b=await chromium.launch(),p=await b.newPage({viewport:{width:1024,height:1024}});
for(const k in art){fs.writeFileSync(`${o}/${k.toLowerCase()}.svg`,svg(k));await p.setContent(`<body style="margin:0">${svg(k)}`);await p.evaluate(()=>document.fonts.ready);await p.waitForTimeout(200);await p.screenshot({path:`${o}/${k.toLowerCase()}.png`})}await b.close()})();
