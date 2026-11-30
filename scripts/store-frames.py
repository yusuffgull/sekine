# Generates fastlane/html-screens/frames/*.html (the 8 store frames). Run before
# scripts/generate-store-screenshots.sh whenever layout or copy changes.

import os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'fastlane', 'html-screens', 'frames'))
K='<div class="kicker"><svg viewBox="0 0 92 50"><path d="M6 44 Q46 -16 86 44" fill="none" stroke="#C9A45C" stroke-width="3.5" stroke-linecap="round"/><g fill="#C9A45C"><circle cx="10.8" cy="37.2" r="3"/><circle cx="18.8" cy="28.9" r="3"/><circle cx="46" cy="14" r="3.4"/><circle cx="51.6" cy="15.1" r="3"/><circle cx="57.2" cy="17.4" r="3"/><circle cx="70" cy="24.8" r="3"/></g></svg>SEKİNE</div>'
LIGHT='background:radial-gradient(1200px 1300px at 50% 62%, #FBF8F1 0%, #F5EFE3 55%, #EAE2CF 100%)'
DARK='background:radial-gradient(1400px 1500px at 50% 70%, #123E33 0%, #0B241F 55%, #071815 100%)'
SH='box-shadow:0 60px 120px rgba(0,0,0,.45),0 16px 36px rgba(0,0,0,.3)'
SHL='box-shadow:0 50px 100px rgba(16,48,42,.22),0 12px 28px rgba(16,48,42,.14)'
def page(name, cls, style, head, sub, main, bg=''):
    open(name+'.html','w').write(f'''<!DOCTYPE html>
<html><head><meta charset="utf-8"><link rel="stylesheet" href="base.css"></head>
<body class="{cls}" style="{style}">
{bg}<div class="header">{K}<div class="headline">{head}</div><div class="sub">{sub}</div></div>
{main}
</body></html>
''')
def pano(x): return f'<img class="abs" src="panorama.svg" style="left:{x}px;top:0;width:3960px;height:2868px">'
def device(src,w,left,top,rot=0,z=2,extra='',cls='',style=''):
    return f'<div class="device {cls}" style="--w:{w}px;left:{left}px;top:{top}px;transform:rotate({rot}deg);z-index:{z};{style}"><img src="assets/{src}">{extra}</div>'
def crop(src,x,y,cw,ch,s,left,top,r=60,z=5,style=''):
    return f'<div class="crop" style="--x:{x};--y:{y};--cw:{cw};--ch:{ch};--s:{s};--r:{r};left:{left}px;top:{top}px;background-image:url(assets/{src});z-index:{z};{style}"></div>'
def strip(src,x,y,cw,ch,s):
    return f'<div class="crop" style="position:relative;display:block;--x:{x};--y:{y};--cw:{cw};--ch:{ch};--s:{s};--r:0;background-image:url(assets/{src});box-shadow:none"></div>'
def cover(raw_y,color):  # hides the screen below raw_y (capture px) inside a .device
    return (f'<div class="abs" style="left:calc(var(--w)*0.022);right:calc(var(--w)*0.022);bottom:calc(var(--w)*0.022);'
            f'top:calc(var(--w)*0.022 + (var(--w) - var(--w)*0.044) * {raw_y} / 1320);background:{color};'
            'border-radius:0 0 calc(var(--w)*0.145) calc(var(--w)*0.145)"></div>')
ARC='<svg class="abs" style="left:0;top:0" width="1320" height="2868"><path d="{d}" fill="none" stroke="#C9A45C" stroke-width="4" stroke-linecap="round" opacity="{o}"/></svg>'

# 1 Vaat — device sized so the canvas ends right under Yatsı (no cut share line)
page('1-hero','', '', 'Reklamsız.<br>Takipsiz.<br><em>Sadece namaz vakti.</em>',
     'Diyanet uyumlu vakitler, vakit bildirimi ve kıble — hesap açmadan.',
     '<div class="abs" style="left:110px;top:800px;padding:14px 30px;border-radius:40px;background:rgba(31,110,90,.10);border:2px solid rgba(31,110,90,.28);color:#1F6E5A;font-size:36px;font-weight:700;letter-spacing:1px;z-index:6">Hesap yok · Veri cihazda</div>'
     + device('raw-home.png',1200,60,900,0,1,cls='fade-bottom',style='--fade:44%'), pano(0))

# 2 Ramazan — exact card crop + clean imsakiye table, below the arc labels
s2=0.932
table=(f'<div class="abs" style="left:90px;top:1790px;width:{round(1224*s2)}px;border-radius:66px;overflow:hidden;background:#fff;{SH};z-index:5">'
       + strip('raw-imsakiye.png',48,400,1224,100,s2) + strip('raw-imsakiye.png',48,1441,1224,734,s2) + '</div>'
       '<div class="abs" style="left:96px;top:1712px;color:rgba(251,246,234,.86);font-size:40px;font-weight:700;letter-spacing:6px;z-index:5">RAMAZAN İMSAKİYESİ · İSTANBUL</div>')
page('2-ramazan','night','', "Ramazan'da<br><em>iftar sayacı</em>",
     'Sahur ve iftar geri sayımı, oruç takibi ve Ramazan boyu imsakiye.',
     crop('raw-ramadan.png',48,522,1224,768,s2,90,930,r=76,style=SH)+table, pano(-1320))

# 3 Bildirim — two clear panels: the lock screen (phone) and the sound setting (outside it)
lock=('<div style="position:absolute;left:0;top:0;width:1320px;height:2868px;transform-origin:0 0;transform:scale(var(--ls));'
 'background:radial-gradient(1500px 1800px at 30% 15%, #2C6B58 0%, #14453A 45%, #0A241E 80%, #061410 100%);overflow:hidden;font-family:-apple-system,sans-serif">'
 '<svg class="abs" style="left:930px;top:66px" width="270" height="56" viewBox="0 0 270 56" fill="#fff">'
 '<rect x="0" y="34" width="11" height="16" rx="3"/><rect x="17" y="25" width="11" height="25" rx="3"/><rect x="34" y="15" width="11" height="35" rx="3"/><rect x="51" y="5" width="11" height="45" rx="3"/>'
 '<path d="M108 50 l-9-10 a13 13 0 0 1 18 0z"/><path d="M90 31 a26 26 0 0 1 36 0 l-6 6.5 a17 17 0 0 0 -24 0z"/><path d="M81 21.5 a39 39 0 0 1 54 0 l-6 6.5 a30 30 0 0 0 -42 0z"/>'
 '<rect x="156" y="9" width="92" height="40" rx="12" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="3.5"/><rect x="162" y="15" width="80" height="28" rx="7"/><rect x="252" y="21" width="6" height="16" rx="3" fill-opacity=".45"/></svg>'
 '<div class="abs" style="left:0;right:0;top:300px;text-align:center;color:rgba(255,248,232,.9);font-size:64px;font-weight:600">20 Şubat Cumartesi</div>'
 '<div class="abs" style="left:0;right:0;top:350px;text-align:center;color:rgba(255,248,232,.96);font-size:330px;font-weight:700;letter-spacing:-8px;line-height:1.1;font-family:\'SF Pro Rounded\',-apple-system,sans-serif">16:30</div>'
 '<div class="abs" style="left:42px;top:1880px;width:1236px;height:300px;border-radius:84px;background:rgba(20,24,22,.72);display:flex;align-items:center;justify-content:center">'
 '<img src="assets/raw-live-activity.png" style="width:1110px;display:block"></div>'
 '<div class="abs" style="left:42px;top:2205px;width:1236px;height:220px;border-radius:72px;background:rgba(235,240,236,.20);display:flex;align-items:center;padding:0 48px;gap:36px">'
 '<img src="assets/icon-1024.png" style="width:114px;height:114px;border-radius:26px;display:block">'
 '<div style="flex:1;color:#fff"><div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font-size:46px;font-weight:600">İkindi Vakti</span>'
 '<span style="font-size:38px;color:rgba(255,255,255,.62)">9 dk önce</span></div><div style="font-size:46px;margin-top:6px;color:rgba(255,255,255,.92)">İkindi vakti girdi.</div></div></div>'
 '<div class="abs" style="left:126px;top:2588px;width:150px;height:150px;border-radius:75px;background:rgba(0,0,0,.32);display:flex;align-items:center;justify-content:center">'
 '<svg width="54" height="74" viewBox="0 0 18 26"><path d="M3 1h12v5l-3 4v14H6V10L3 6z" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"/></svg></div>'
 '<div class="abs" style="left:1044px;top:2588px;width:150px;height:150px;border-radius:75px;background:rgba(0,0,0,.32);display:flex;align-items:center;justify-content:center">'
 '<svg width="74" height="58" viewBox="0 0 26 20"><path d="M2 5h5l2-3h8l2 3h5v13H2z" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"/><circle cx="13" cy="11" r="4" fill="none" stroke="#fff" stroke-width="2"/></svg></div>'
 '<div class="abs" style="left:510px;top:2810px;width:300px;height:15px;border-radius:8px;background:rgba(255,255,255,.8)"></div></div>')
w3=960; s3=(w3-2*w3*0.022)/1320
dev3=(f'<div class="device" style="--w:{w3}px;left:{(1320-w3)//2}px;top:1030px;z-index:2"><div style="position:relative;width:100%;height:100%;border-radius:calc(var(--w)*0.145);overflow:hidden;--ls:{s3:.4f}">{lock}</div></div>')
panel=('<div class="abs" style="left:110px;top:690px;color:rgba(251,246,234,.86);font-size:34px;font-weight:700;letter-spacing:6px;z-index:5">AYARLAR · BİLDİRİMLER</div>'
       + crop('raw-settings.png',62,673,1195,148,0.8,182,742,r=46,z=6,style=SH)
       + crop('raw-settings.png',62,1159,1195,148,0.8,182,876,r=46,z=6,style=SH))
page('3-bildirim','night','', 'Vakit girince<br><em>haber verir</em>',
     "Bildirim sesini siz seçin; Ramazan'da kilit ekranında iftar sayacı.",
     dev3+panel, pano(-2640))

# 5 Widget — the real home screen (icons + widgets) at its own moment, 14:40 before İkindi
page('5-widget','night',DARK, 'Ana ekranınızda<br><em>sıradaki vakit</em>',
     "Geri sayımlı widget'lar: küçük ve orta boy.",
     device('raw-widgets-home.png',1000,160,690,0,2),
     ARC.format(d='M-120 2700 Q660 300 1440 2700',o='.85'))

# 6 Watch — clean vector Apple Watch-style case (no Apple assets), live capture at the demo moment
cw,ch=1000,1180; cl=(1320-cw)//2-24; ct=900; ins=86; sw=cw-2*ins; ws=sw/422
band=lambda top,h,fade: (f'<div class="abs" style="left:{cl+round(cw*0.13)}px;top:{top}px;width:{round(cw*0.74)}px;height:{h}px;'
      'background:linear-gradient(90deg,#173029,#24453c 50%,#173029);'
      f'border-radius:{"0 0 70px 70px" if fade else "70px 70px 0 0"};'
      + ('-webkit-mask-image:linear-gradient(180deg,transparent 0%,#000 75%);' if fade else '') + 'z-index:1"></div>')
holes=''.join(f'<div class="abs" style="left:{cl+cw//2-14}px;top:{ct+ch+260+i*130}px;width:28px;height:28px;border-radius:14px;background:#0d1d19;box-shadow:inset 0 3px 5px rgba(0,0,0,.6);z-index:2"></div>' for i in range(3))
watch=(band(720,ct-720+120,True) + band(ct+ch-120,2868-(ct+ch-120),False) + holes +
  f'<div class="abs" style="left:{cl}px;top:{ct}px;width:{cw}px;height:{ch}px;border-radius:250px;'
  'background:linear-gradient(160deg,#5a5e62 0%,#2a2d30 30%,#1a1c1e 60%,#3b3f42 100%);'
  'box-shadow:0 90px 160px rgba(0,0,0,.35),0 24px 48px rgba(0,0,0,.25),inset 0 0 0 4px rgba(255,255,255,.10),inset 0 6px 10px rgba(255,255,255,.12);z-index:3">'
  f'<div class="abs" style="left:26px;top:26px;width:{cw-52}px;height:{ch-52}px;border-radius:226px;background:#050505;box-shadow:inset 0 0 0 2px rgba(255,255,255,.06)"></div>'
  f'<div class="abs" style="left:{ins}px;top:{ins}px;width:{sw}px;height:{ch-2*ins}px;border-radius:170px;overflow:hidden;background:#000">'
  f'<img src="assets/watch-home.png" style="width:100%;display:block">'
  f'<div class="abs" style="left:{round(270*ws)}px;top:{round(30*ws)}px;width:{round(130*ws)}px;height:{round(56*ws)}px;background:#000;color:#fff;text-align:right;font-family:-apple-system,sans-serif;font-weight:600;font-size:{round(32*ws)}px;line-height:{round(56*ws)}px;font-variant-numeric:tabular-nums;padding-right:{round(4*ws)}px">10:30</div>'
  f'<div class="abs" style="left:0;right:0;bottom:0;height:200px;background:linear-gradient(180deg,rgba(0,0,0,0),#000 85%)"></div></div>'
  '<div class="abs" style="left:0;top:0;right:0;bottom:0;border-radius:250px;background:linear-gradient(155deg,rgba(255,255,255,.10),rgba(255,255,255,0) 35%);pointer-events:none"></div></div>'
  f'<div class="abs" style="left:{cl+cw-18}px;top:{ct+300}px;width:64px;height:170px;border-radius:18px;background:repeating-linear-gradient(180deg,#6a6e72 0 6px,#3a3d40 6px 12px);box-shadow:inset 0 0 0 2px rgba(0,0,0,.25);z-index:2"></div>'
  f'<div class="abs" style="left:{cl+cw-10}px;top:{ct+560}px;width:36px;height:230px;border-radius:16px;background:linear-gradient(90deg,#2a2d30,#55595d,#2a2d30);z-index:2"></div>')
page('6-watch','',LIGHT, 'Vakit<br><em>bileğinizde</em>',
     "Sıradaki vakit, geri sayım ve günün vakitleri. Apple Watch uygulaması Premium'a dahildir.",
     watch, ARC.format(d='M-60 2500 Q660 -120 1380 2500',o='1'))

# 6 Kıble — full phone (tab bar uncut) + separate kıble saati card
kcard=(f'<div class="abs" style="left:90px;top:2530px;width:1140px;height:290px;border-radius:64px;background:#FFFDF8;{SHL};display:flex;align-items:center;gap:44px;padding:0 64px;z-index:5">'
  '<svg width="150" height="150" viewBox="0 0 100 100"><circle cx="50" cy="50" r="20" fill="#C9A45C"/><g stroke="#C9A45C" stroke-width="7" stroke-linecap="round">'
  + ''.join(f'<line x1="{50+31*__import__("math").cos(a*0.7854):.1f}" y1="{50+31*__import__("math").sin(a*0.7854):.1f}" x2="{50+43*__import__("math").cos(a*0.7854):.1f}" y2="{50+43*__import__("math").sin(a*0.7854):.1f}"/>' for a in range(8))
  + '</g></svg><div><div style="font-size:44px;font-weight:700;letter-spacing:5px;color:#9A7A3A">KIBLE SAATİ · İSTANBUL</div>'
  '<div style="font-size:120px;font-weight:800;color:#10302A;line-height:1.05;font-variant-numeric:tabular-nums">10:59</div>'
  '<div style="font-size:40px;color:rgba(16,48,42,.72)">Bu saatte güneşe dönün: tam kıble (152°)</div></div></div>')
page('7-kible','night',DARK, 'Kıbleyi bulun;<br><em>pusula yoksa<br>güneşe dönün</em>',
     'Kıble yönü derecesiyle; kıble saati her gün konumunuza göre hesaplanır.',
     device('raw-qibla.png',780,270,800,0,2)+kcard,
     ARC.format(d='M-60 2500 Q660 -120 1380 2500',o='.9'))

# 7 Aylık — Berlin, real Diyanet data; location chip from the app's own Bugün header
chip=crop('raw-home-berlin.png',360,250,600,240,1.0,360,700,r=60,z=6,style=SHL)
page('4-aylik','',LIGHT, 'Aylık vakitler,<br><em>tek bakışta</em>',
     "Türkiye ve Avrupa'da Diyanet uyumlu vakitler. Örnek: Berlin, Aralık 2026.",
     chip+device('raw-monthly-berlin.png',1080,120,960,-3,3),
     ARC.format(d='M-200 2300 Q660 -500 1520 2300',o='.9'))

# 8 Kaza — large device close-up (bleeds left/right), no empty bottom
page('8-kaza','',LIGHT, 'Kaza borcunuzu<br><em>takip edin</em>',
     'Kıldıkça azalır, seriniz büyür. Vakitler, bildirimler, kıble ve kaza sayacı ücretsiz.',
     device('raw-kaza.png',1200,60,760,0,2,cover(1985,'#F7F4EE'),cls='fade-bottom',style='--fade:70%'),
     ARC.format(d='M-100 2200 Q660 -200 1420 2200',o='1'))
