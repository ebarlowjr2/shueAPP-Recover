"use strict";exports.id=283,exports.ids=[283],exports.modules={13283:(a,b,c)=>{c.d(b,{IF:()=>w,jX:()=>E});var d=c(21124),e=c(24515),f=c(3991),g=c.n(f),h=c(4766),i=c(26927);c(38301);var j=c(66176);let k={grey50:"#F0F1F3",grey200:"#B9BEC7",grey400:"#858D9D"};h.Ay.h1`
  font-family: 'Geist', sans-serif;
  font-weight: 600;
  font-style: normal;
  font-size: 2rem;
  line-height: 2.25rem;
  letter-spacing: 0;
  color: ${k.grey200};
  margin: 0;
`,h.Ay.span`
  font-family: 'Geist', sans-serif;
  font-weight: 400;
  font-size: 0.875rem;
  line-height: 1.25rem;
  color: ${k.grey400};
`,h.Ay.span`
  font-family: 'Geist', sans-serif;
  font-weight: 400;
  font-size: 0.75rem;
  line-height: 1rem;
  color: ${k.grey400};
`,h.Ay.span`
  font-family: 'Geist', sans-serif;
  font-weight: 500;
  font-size: 1rem;
  line-height: 1.5rem;
  color: ${k.grey200};
`;let l=h.Ay.span`
  font-family: 'Geist', sans-serif;
  font-weight: 400;
  font-style: normal;
  font-size: 8px;
  line-height: 11px;
  letter-spacing: 0;
  text-transform: capitalize;
  color: ${k.grey400};
`,m=h.Ay.h3`
  font-family: 'Geist', sans-serif;
  font-weight: 500;
  font-style: normal;
  font-size: 14px;
  line-height: 16px;
  letter-spacing: 0;
  text-transform: capitalize;
  color: ${k.grey200};
  margin: 0;
`;h.Ay.span`
  font-family: 'Geist', sans-serif;
  font-weight: 500;
  font-style: normal;
  font-size: 16px;
  line-height: 24px;
  letter-spacing: 0;
  text-transform: capitalize;
  color: ${k.grey200};
`;let n=h.Ay.span`
  font-family: 'Geist', sans-serif;
  font-weight: 400;
  font-style: normal;
  font-size: 8px;
  line-height: 11px;
  letter-spacing: 0;
  text-transform: capitalize;
  color: ${k.grey200};
`;function o({brand:a}){return(0,d.jsx)(l,{children:a??"Unknown Brand"})}function p({name:a}){return(0,d.jsx)(m,{children:a??"Untitled"})}function q({hasPrices:a,minPrice:b,maxPrice:c,sizesLength:e}){return(0,d.jsxs)("div",{style:{display:"flex",alignItems:"center",justifyContent:"space-between"},children:[(0,d.jsx)(m,{as:"span",style:{fontWeight:500},children:a?b===c?(0,j.$g)(b):`${(0,j.$g)(b)} - ${(0,j.$g)(c)}`:"Unavailable"}),(0,d.jsxs)(n,{children:[e," ",1===e?"size":"sizes"]})]})}h.Ay.h3`
  font-family: 'Geist', sans-serif;
  font-weight: 700;
  font-style: normal;
  font-size: 24px;
  line-height: 34px;
  letter-spacing: 0;
  text-transform: lowercase;
  color: ${k.grey200};
  margin: 0;
`,h.Ay.p`
  font-family: 'Geist', sans-serif;
  font-weight: 400;
  font-style: normal;
  font-size: 12px;
  line-height: 16px;
  letter-spacing: 0;
  text-transform: none;
  color: ${k.grey50};
  margin: 0;
`;let r=function({product:a}){let b=[],c=(b=Array.isArray(a.sizes)&&a.sizes.length?a.sizes:a.lowestResellPrice&&"object"==typeof a.lowestResellPrice?Object.entries(a.lowestResellPrice).map(([a,b])=>({size:String(a),price:Number(b)||0})):[]).map(a=>null==a?NaN:"number"==typeof a?a:"string"==typeof a?Number(a.replace(/[^0-9.-]+/g,"")):"number"==typeof a.price?a.price:Number(a?.price??a?.amount??NaN)).filter(a=>Number.isFinite(a)),e=c.length>0,f=e?Math.min(...c):void 0,g=e?Math.max(...c):void 0,h=a.name||a.shoeName||a.title||a.styleID||"Untitled",i=a.brand||a.maker||"Unknown Brand";return a.colorway||a.color,(0,d.jsxs)("div",{children:[(0,d.jsx)(o,{brand:i}),(0,d.jsx)(p,{name:h}),(0,d.jsx)(q,{hasPrices:e,minPrice:f,maxPrice:g,sizesLength:b.length})]})},s=(0,h.Ay)(g())`
  display: flex;
  justify-content: center;
  align-items: center;
  text-decoration: none;
  color: inherit;
`,t=(0,h.Ay)(i.Zp).attrs(a=>({className:`cursor-pointer overflow-hidden transition-all hover:shadow-lg max-w-[17.5rem] ${a.className??""}`}))`
  height: 420px;
  display: flex;
  flex-direction: column;
  align-items: initial;
  justify-content: space-between;
`,u=(0,h.Ay)(i.Wu).attrs(a=>({className:`p-4 ${a.className??""}`}))``,v=h.Ay.div.attrs(a=>({className:` ${a.className??""}`}))`
  width: 100%;
  max-width: 280px;
`;function w({product:a,children:b}){return(0,d.jsx)(s,{href:`/p/${a.id}`,children:(0,d.jsxs)(t,{children:[(0,d.jsx)(v,{children:(0,d.jsx)(e.default,{src:(Array.isArray(a.images)?a.images[0]&&("object"==typeof a.images[0]?a.images[0].url:a.images[0]):void 0)||a.thumbnail||"/placeholder-shoe.svg",alt:a.name,width:280,height:320})}),(0,d.jsx)(u,{children:b??(0,d.jsx)(r,{product:a})})]})})}var x=c(44943);function y({children:a,className:b}){return(0,d.jsx)("div",{className:(0,x.cn)("flex items-center justify-center bg-card text-card-foreground","w-[171px] h-[200px] border border-border/60 rounded-lg","opacity-100",b),style:{borderRadius:8,borderWidth:.5,opacity:1,transform:"rotate(0deg)",position:"relative",overflow:"visible"},children:a})}let z=({size:a=16,color:b="#F0F1F3",...c})=>(0,d.jsx)("svg",{width:a,height:a,viewBox:"0 0 16 16",fill:"none",xmlns:"http://www.w3.org/2000/svg",...c,children:(0,d.jsx)("path",{d:"M8 14s-5.053-3.053-6.364-5.364C.053 6.053 2.053 3 5 3c1.657 0 3 1.343 3 3 0-1.657 1.343-3 3-3 2.947 0 4.947 3.053 3.364 5.636C13.053 10.947 8 14 8 14z",stroke:b,strokeWidth:"1",fill:"none"})}),A=(0,h.Ay)(g())`
  display: flex;
  justify-content: center;
  align-items: center;
  text-decoration: none;
  color: inherit;
`,B=h.Ay.div`
  display: flex;
  flex-direction: column;
  height: 100%;
  width: 100%;
`,C=h.Ay.div`
  width: 100%;
  height: 120px;
  overflow: hidden;
  display: flex;
  align-items: flex-start;
  justify-content: center;
  border-top-left-radius: 8px;
  border-top-right-radius: 8px;
  position: relative;
`,D=h.Ay.div`
  width: 100%;
  flex-direction: column;
  padding: 0rem 0.5rem;
`;function E({product:a,children:b,verified:c,showHeart:f,auctionLive:g,onlyXLeft:h}){return(0,d.jsx)(A,{href:`/p/${a.id}`,children:(0,d.jsx)(y,{children:(0,d.jsxs)(B,{children:[(0,d.jsxs)(C,{style:{position:"relative"},children:[(0,d.jsx)(e.default,{src:(Array.isArray(a.images)?a.images[0]&&("object"==typeof a.images[0]?a.images[0].url:a.images[0]):void 0)||a.thumbnail||"/placeholder-shoe.svg",alt:a.name,width:171,height:120,style:{objectFit:"cover",width:"100%",height:"100%"}}),c&&(0,d.jsx)("div",{style:{position:"absolute",top:8,left:8,background:"#F0F1F3",color:"#667185",borderRadius:4,fontFamily:"Geist",fontWeight:400,fontSize:12,lineHeight:"16px",padding:"0 8px",height:16,display:"flex",alignItems:"center",zIndex:2},children:"Verified"}),f&&(0,d.jsx)("div",{style:{position:"absolute",top:8,right:8,width:20,height:20,background:"rgba(16,25,40,0.2)",borderRadius:"50%",display:"flex",alignItems:"center",justifyContent:"center",zIndex:2},children:(0,d.jsx)(z,{size:14,color:"#F0F1F3"})}),(g||h)&&(0,d.jsxs)("div",{style:{position:"absolute",right:8,bottom:8,display:"flex",flexDirection:"column",gap:4,zIndex:2,alignItems:"flex-end"},children:[g&&(0,d.jsx)("div",{style:{background:"#FF3B30",color:"#fff",borderRadius:4,fontFamily:"Geist",fontWeight:400,fontSize:12,lineHeight:"16px",padding:"0 8px",height:16,display:"flex",alignItems:"center"},children:"Auction Live"}),h&&(0,d.jsx)("div",{style:{background:"rgba(7,11,17,0.3)",color:"#F0F1F3",borderRadius:4,fontFamily:"Geist",fontWeight:400,fontSize:12,lineHeight:"16px",padding:"0 8px",height:16,display:"flex",alignItems:"center"},children:`Only ${h} Left`})]})]}),(0,d.jsx)(D,{children:b??(0,d.jsx)(r,{product:a})})]})})})}},26927:(a,b,c)=>{c.d(b,{BT:()=>i,Wu:()=>j,ZB:()=>h,Zp:()=>f,aR:()=>g});var d=c(21124);c(38301);var e=c(44943);function f({className:a,...b}){return(0,d.jsx)("div",{"data-slot":"card",className:(0,e.cn)("bg-card text-card-foreground flex flex-col gap-6 rounded-xl border py-6 shadow-sm",a),...b})}function g({className:a,...b}){return(0,d.jsx)("div",{"data-slot":"card-header",className:(0,e.cn)("@container/card-header grid auto-rows-min grid-rows-[auto_auto] items-start gap-1.5 px-6 has-data-[slot=card-action]:grid-cols-[1fr_auto] [.border-b]:pb-6",a),...b})}function h({className:a,...b}){return(0,d.jsx)("div",{"data-slot":"card-title",className:(0,e.cn)("leading-none font-semibold tracking-tight",a),...b})}function i({className:a,...b}){return(0,d.jsx)("div",{"data-slot":"card-description",className:(0,e.cn)("text-muted-foreground text-sm",a),...b})}function j({className:a,...b}){return(0,d.jsx)("div",{"data-slot":"card-content",className:(0,e.cn)("px-6",a),...b})}},66176:(a,b,c)=>{c.d(b,{$g:()=>f,Cj:()=>h,Yq:()=>g,d$:()=>e});let d=[];function e(){return d}function f(a){return new Intl.NumberFormat("en-US",{style:"currency",currency:"USD",minimumFractionDigits:0,maximumFractionDigits:0}).format(a)}function g(a){return new Date(a).toLocaleDateString("en-US",{year:"numeric",month:"short",day:"numeric"})}function h(a){let b=new Date().getTime(),c=new Date(a).getTime()-b;if(c<=0)return"Ended";let d=Math.floor(c/864e5),e=Math.floor(c%864e5/36e5),f=Math.floor(c%36e5/6e4);return d>0?`${d}d ${e}h`:e>0?`${e}h ${f}m`:`${f}m`}}};