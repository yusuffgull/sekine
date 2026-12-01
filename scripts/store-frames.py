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

# 1 Vaat — smaller phone so the countdown card is visible at first glance + three-icon strip
def chip_svg(kind):
    base='fill="none" stroke="#1F6E5A" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"'
    glyph={'ad':'<rect x="9" y="12" width="22" height="16" rx="3"/><path d="M14 18h12M14 23h8"/>',
           'eye':'<path d="M6 20c4-7 9-10 14-10s10 3 14 10c-4 7-9 10-14 10S10 27 6 20z"/><circle cx="20" cy="20" r="4"/>',
           'user':'<circle cx="20" cy="14" r="5"/><path d="M9 32c1-7 6-10 11-10s10 3 11 10"/>'}[kind]
    return f'<svg width="44" height="44" viewBox="0 0 40 40" {base}>{glyph}<path d="M8 33L32 7" stroke="#C0392B" stroke-width="3.6"/></svg>'
def chip(kind,text):
    return (f'<div style="display:flex;align-items:center;gap:12px;padding:12px 26px 12px 16px;border-radius:44px;background:rgba(31,110,90,.10);'
            f'border:2px solid rgba(31,110,90,.28);color:#1F6E5A;font-size:34px;font-weight:700">{chip_svg(kind)}{text}</div>')
strip1='<div class="abs" style="left:110px;top:800px;display:flex;gap:20px;z-index:6">'+chip('ad','0 reklam')+chip('eye','0 takip')+chip('user','hesap yok')+'</div>'
page('1-hero','', '', 'Reklamsız.<br>Takipsiz.<br><em>Sadece namaz vakti.</em>',
     'Diyanet uyumlu vakitler, vakit bildirimi ve kıble.',
     strip1 + device('raw-home.png',1040,140,930,0,1,cls='fade-bottom',style='--fade:50%;--fade-end:78%'), pano(0))

# 2 Ramazan — exact card crop + clean imsakiye table, below the arc labels
s2=0.932
table=(f'<div class="abs" style="left:90px;top:1790px;width:{round(1224*s2)}px;border-radius:66px;overflow:hidden;background:#fff;{SH};z-index:5">'
       + strip('raw-imsakiye.png',48,400,1224,100,s2) + strip('raw-imsakiye.png',48,1441,1224,734,s2) + '</div>'
       '<div class="abs" style="left:96px;top:1712px;color:rgba(251,246,234,.86);font-size:40px;font-weight:700;letter-spacing:6px;z-index:5">RAMAZAN İMSAKİYESİ · İSTANBUL</div>')
page('2-ramazan','night','', "Ramazan'da<br><em>iftar sayacı</em>",
     'Sahur ve iftar geri sayımı, oruç takibi ve Ramazan boyu imsakiye.',
     crop('raw-ramadan.png',48,522,1224,768,s2,90,930,r=76,style=SH)+table, pano(-1320))

# 3 Bildirim — one message: the notification is the hero (Live Activity under it), settings panel outside the phone
lock=('<div style="position:absolute;left:0;top:0;width:1320px;height:2868px;transform-origin:0 0;transform:scale(var(--ls));'
 'background:radial-gradient(1500px 1800px at 30% 15%, #2C6B58 0%, #14453A 45%, #0A241E 80%, #061410 100%);overflow:hidden;font-family:-apple-system,sans-serif">'
 '<svg class="abs" style="left:930px;top:66px" width="270" height="56" viewBox="0 0 270 56" fill="#fff">'
 '<rect x="0" y="34" width="11" height="16" rx="3"/><rect x="17" y="25" width="11" height="25" rx="3"/><rect x="34" y="15" width="11" height="35" rx="3"/><rect x="51" y="5" width="11" height="45" rx="3"/>'
 '<path d="M108 50 l-9-10 a13 13 0 0 1 18 0z"/><path d="M90 31 a26 26 0 0 1 36 0 l-6 6.5 a17 17 0 0 0 -24 0z"/><path d="M81 21.5 a39 39 0 0 1 54 0 l-6 6.5 a30 30 0 0 0 -42 0z"/>'
 '<rect x="156" y="9" width="92" height="40" rx="12" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="3.5"/><rect x="162" y="15" width="80" height="28" rx="7"/><rect x="252" y="21" width="6" height="16" rx="3" fill-opacity=".45"/></svg>'
 '<div class="abs" style="left:0;right:0;top:290px;text-align:center;color:rgba(255,248,232,.9);font-size:64px;font-weight:600">20 Şubat Cumartesi</div>'
 '<div class="abs" style="left:0;right:0;top:340px;text-align:center;color:rgba(255,248,232,.96);font-size:330px;font-weight:700;letter-spacing:-8px;line-height:1.1;font-family:\'SF Pro Rounded\',-apple-system,sans-serif">16:30</div>'
 '<div class="abs" style="left:42px;top:860px;width:1236px;height:340px;border-radius:90px;background:rgba(20,24,22,.72);display:flex;align-items:center;justify-content:center">'
 '<img src="assets/raw-live-activity.png" style="width:1200px;display:block"></div>'
 '<div class="abs" style="left:42px;top:1240px;width:1236px;height:290px;border-radius:84px;background:rgba(235,240,236,.22);display:flex;align-items:center;padding:0 54px;gap:42px">'
 '<img src="assets/icon-1024.png" style="width:150px;height:150px;border-radius:34px;display:block">'
 '<div style="flex:1;color:#fff"><div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font-size:58px;font-weight:600">İkindi Vakti</span>'
 '<span style="font-size:42px;color:rgba(255,255,255,.62)">9 dk önce</span></div><div style="font-size:56px;margin-top:10px;color:rgba(255,255,255,.92)">İkindi vakti girdi.</div></div></div>'
 '</div>')
w3=1160; s3=(w3-2*w3*0.022)/1320
dev3=(f'<div class="device fade-bottom" style="--w:{w3}px;--fade:46%;--fade-end:58%;left:{(1320-w3)//2}px;top:740px;z-index:2"><div style="position:relative;width:100%;height:100%;border-radius:calc(var(--w)*0.145);overflow:hidden;--ls:{s3:.4f}">{lock}</div></div>')
panel=('<div class="abs" style="left:96px;top:2250px;color:rgba(251,246,234,.86);font-size:34px;font-weight:700;letter-spacing:6px;z-index:5">AYARLAR · BİLDİRİMLER</div>'
       + crop('raw-settings.png',62,673,1195,148,0.95,92,2306,r=52,z=6,style=SH)
       + crop('raw-settings.png',62,1159,1195,148,0.95,92,2460,r=52,z=6,style=SH))
page('3-bildirim','night','', 'Vakit girince<br><em>haber verir</em>',
     "Vakti girince bildirim; Ramazan'da iftar sayacı kilit ekranınızda.",
     dev3+panel, pano(-2640))

# 4 Aylık — Berlin, real Diyanet data, flat (no tilt)
chip4=crop('raw-home-berlin.png',360,250,600,240,1.0,360,690,r=60,z=6,style=SHL)
page('4-aylik','',LIGHT, 'Aylık vakitler,<br><em>tek bakışta</em>',
     "Berlin'den Lyon'a, gurbette de Diyanet uyumlu vakit. Türkiye ve Avrupa'da.",
     chip4+device('raw-monthly-berlin.png',1040,140,960,0,3),
     ARC.format(d='M-200 2300 Q660 -500 1520 2300',o='.9'))

# 5 Widget + Apple Watch — real home screen (14:40) and the watch app at the same moment
def watch_html(cl,ct,cw,clock):
    ch=round(cw*1.18); ins=round(cw*0.086); sw=cw-2*ins; ws=sw/422; k=cw/1000
    band=lambda top,h,up: (f'<div class="abs" style="left:{cl+round(cw*0.13)}px;top:{top}px;width:{round(cw*0.74)}px;height:{h}px;'
        'background:linear-gradient(90deg,#173029,#24453c 50%,#173029);'
        f'border-radius:{"70px 70px 0 0" if up else "0 0 70px 70px"};'
        f'-webkit-mask-image:linear-gradient({"180deg,#000 0%,transparent 100%" if up else "0deg,#000 0%,transparent 100%"});z-index:1"></div>')
    return (band(ct-190,330,False) + band(ct+ch-140,330,True) +
      f'<div class="abs" style="left:{cl}px;top:{ct}px;width:{cw}px;height:{ch}px;border-radius:{round(250*k)}px;'
      'background:linear-gradient(160deg,#5a5e62 0%,#2a2d30 30%,#1a1c1e 60%,#3b3f42 100%);'
      'box-shadow:0 70px 120px rgba(0,0,0,.45),0 20px 40px rgba(0,0,0,.3),inset 0 0 0 4px rgba(255,255,255,.10),inset 0 6px 10px rgba(255,255,255,.12);z-index:3">'
      f'<div class="abs" style="left:{round(26*k)}px;top:{round(26*k)}px;width:{cw-round(52*k)}px;height:{ch-round(52*k)}px;border-radius:{round(226*k)}px;background:#050505;box-shadow:inset 0 0 0 2px rgba(255,255,255,.06)"></div>'
      f'<div class="abs" style="left:{ins}px;top:{ins}px;width:{sw}px;height:{ch-2*ins}px;border-radius:{round(170*k)}px;overflow:hidden;background:#000">'
      f'<img src="assets/watch-home.png" style="width:100%;display:block">'
      f'<div class="abs" style="left:{round(270*ws)}px;top:{round(30*ws)}px;width:{round(130*ws)}px;height:{round(56*ws)}px;background:#000;color:#fff;text-align:right;font-family:-apple-system,sans-serif;font-weight:600;font-size:{round(32*ws)}px;line-height:{round(56*ws)}px;font-variant-numeric:tabular-nums;padding-right:{round(4*ws)}px">{clock}</div>'
      f'<div class="abs" style="left:0;right:0;bottom:0;height:{round(200*k)}px;background:linear-gradient(180deg,rgba(0,0,0,0),#000 85%)"></div></div>'
      f'<div class="abs" style="left:0;top:0;right:0;bottom:0;border-radius:{round(250*k)}px;background:linear-gradient(155deg,rgba(255,255,255,.10),rgba(255,255,255,0) 35%)"></div></div>'
      f'<div class="abs" style="left:{cl+cw-round(18*k)}px;top:{ct+round(300*k)}px;width:{round(64*k)}px;height:{round(170*k)}px;border-radius:{round(18*k)}px;background:repeating-linear-gradient(180deg,#6a6e72 0 5px,#3a3d40 5px 10px);z-index:2"></div>'
      f'<div class="abs" style="left:{cl+cw-round(10*k)}px;top:{ct+round(560*k)}px;width:{round(36*k)}px;height:{round(230*k)}px;border-radius:{round(16*k)}px;background:linear-gradient(90deg,#2a2d30,#55595d,#2a2d30);z-index:2"></div>')
prem=('<div class="abs" style="left:700px;top:1810px;width:540px;text-align:center;z-index:6"><span style="white-space:nowrap;display:inline-block;padding:14px 30px;border-radius:44px;'
      'background:linear-gradient(135deg,#E3CB92,#C9A45C);color:#3a2a05;font-size:30px;font-weight:800;letter-spacing:2px;box-shadow:0 16px 40px rgba(0,0,0,.35)">APPLE WATCH · PREMIUM</span></div>')
page('5-widget','night',DARK, 'Widget ve<br><em>Apple Watch</em>',
     "Ana ekranda widget, bileğinizde sıradaki vakit. Apple Watch Premium'a dahildir.",
     device('raw-widgets-home.png',900,60,730,0,2) + watch_html(700,1950,540,'14:40') + prem,
     ARC.format(d='M-120 2700 Q660 300 1440 2700',o='.85'))

# 6 Zikir — two real screens: Tesbih and the Zikir list, layered (no phone, split layout)
page('6-zikir','',LIGHT, 'Dijital tesbih,<br><em>zikir sayacı</em>',
     'Tur sayacı, 33 ve 99 hedefi. Esmaül Hüsna, dualar ve kaza takibi de uygulamada.',
     crop('raw-tesbih.png',50,380,1220,1380,0.74,40,780,r=70,z=5,style=SHL+';border:2px solid rgba(31,110,90,.14)')
     + crop('raw-zikir.png',63,508,1194,1207,0.8,300,1770,r=70,z=6,style=SHL+';border:2px solid rgba(31,110,90,.14)'),
     ARC.format(d='M-60 2500 Q660 -120 1380 2500',o='.9'))

# 7 Kıble — phone + kıble saati card placed over the screen's empty lower area (no invented UI)
import math
rays=''.join(f'<line x1="{50+31*math.cos(a*0.7854):.1f}" y1="{50+31*math.sin(a*0.7854):.1f}" x2="{50+43*math.cos(a*0.7854):.1f}" y2="{50+43*math.sin(a*0.7854):.1f}"/>' for a in range(8))
kcard=(f'<div class="abs" style="left:90px;top:2273px;width:1140px;height:290px;border-radius:64px;background:#FFFDF8;{SHL};display:flex;align-items:center;gap:44px;padding:0 64px;z-index:5">'
  f'<svg width="150" height="150" viewBox="0 0 100 100"><circle cx="50" cy="50" r="20" fill="#C9A45C"/><g stroke="#C9A45C" stroke-width="7" stroke-linecap="round">{rays}</g></svg>'
  '<div><div style="font-size:44px;font-weight:700;letter-spacing:5px;color:#9A7A3A">KIBLE SAATİ · İSTANBUL</div>'
  '<div style="font-size:120px;font-weight:800;color:#10302A;line-height:1.05;font-variant-numeric:tabular-nums">11:00</div>'
  '<div style="font-size:40px;color:rgba(16,48,42,.72)">Bu saatte güneşe dönün: tam kıble (152°)</div></div></div>')
page('7-kible','night',DARK, 'Kıbleyi bulun;<br><em>pusula yoksa<br>güneşe dönün</em>',
     'Kıble yönü derecesiyle; kıble saati her gün konumunuza göre hesaplanır.',
     device('raw-qibla.png',980,170,780,0,2)+kcard,
     ARC.format(d='M-60 2500 Q660 -120 1380 2500',o='.9'))

# 8 Kaza — real list incl. the İstatistik section (Premium), no invented UI
pchip=('<div class="abs" style="left:720px;top:2372px;padding:10px 26px;border-radius:40px;background:linear-gradient(135deg,#E3CB92,#C9A45C);color:#3a2a05;font-size:30px;font-weight:800;letter-spacing:2px;z-index:6">GEÇMİŞ İSTATİSTİK · PREMİUM</div>')
page('8-kaza','',LIGHT, 'Kaza borcunuzu<br><em>takip edin</em>',
     'Kıldıkça azalır, seriniz büyür. Vakitler, bildirimler, kıble ve kaza sayacı ücretsiz.',
     device('raw-kaza.png',1100,110,740,0,2,'',cls='fade-bottom',style='--fade:78%;--fade-end:90%') + pchip,
     ARC.format(d='M-100 2200 Q660 -200 1420 2200',o='1'))
