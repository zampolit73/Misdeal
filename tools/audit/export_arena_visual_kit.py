from pathlib import Path
import re, json, base64, hashlib, shutil, csv, textwrap, os
from PIL import Image
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

BASE="77236fb89f9fa2458ae1af36e495ce4ec07e06d6"
ROOT=Path("arena-audit-kit")
ROOT.mkdir(exist_ok=True)
for d in ["02_ACT_I","03_ACT_II","05_GAMEPLAY_SCREENSHOTS"]: (ROOT/d).mkdir(exist_ok=True)
src=Path("scripts/battle/authored_backdrop.gd").read_text()
const=dict(re.findall(r'const (ARENA_\w+) := "([^"]+)"',src))
pmap={const[k]:p for k,p in re.findall(r'(ARENA_\w+): "res://([^"]+)"',src) if k in const}
overrides={"defiled_laboratory":re.search(r'LABORATORY_PLATE_PATH := "res://([^"]+)"',src)[1],"grave_bell":re.search(r'GRAVE_BELL_PLATE_PATH := "res://([^"]+)"',src)[1],"funeral_procession":re.search(r'FUNERAL_PROCESSION_PLATE_PATH := "res://([^"]+)"',src)[1]}
def field(s,k):
    m=re.search(r'^'+re.escape(k)+r' = "((?:\\.|[^"\\])*)"',s,re.M)
    return m[1].replace(r'\n',' ').replace(r'\"','"') if m else ""
def names(s,k):
    m=re.search(r'^'+re.escape(k)+r' = PackedStringArray\((.*?)\)',s,re.M)
    return ", ".join(re.findall(r'"([^"]*)"',m[1])) if m else ""
rows=[]
for f in sorted(Path("resources/encounters").glob("*.tres")):
    s=f.read_text()
    if 'script_class="EncounterData"' not in s: continue
    id=field(s,"encounter_id"); arena=field(s,"arena_id")
    if id.startswith("act2") or not id or arena not in pmap: continue
    rows.append(dict(act="I",id=id,arena=arena,title=field(s,"title"),context=field(s,"card_text"),enemies=names(s,"enemy_names"),wave=names(s,"second_wave_names"),hint=field(s,"formation_hint") or field(s,"planning_hint"),path=overrides.get(id,pmap[arena]),source=str(f)))
act2=Path("scripts/dev/act2_deck_battle.gd").read_text()
paths=dict(re.findall(r'"(act2_[^"]+)": \{"plate": "res://([^"]+)"',act2))
fallback=re.findall(r'"res://([^"]+\.webp)"',act2.split("const PLATES := [")[1].split("]")[0])
cards=json.loads(Path("resources/act2/southern_road_deck.json").read_text())
if isinstance(cards,dict): cards=cards.get("cards",cards.get("data"))
cards=[c for c in cards if "fight" in c]
cards.append(dict(id="act2_gart_xiii",title="Гарт, хозяин Южной дороги",description="Гарт удерживает возчиков и обоз у городских ворот. Разбейте заслон и освободите дорогу.",tier=2,fight={"pattern":"sc","wave":"gc"}))
roles={"s":"Щитоносец","c":"Арбалетчик","a":"Дозорный","m":"Полевой лекарь","t":"Ловчий","k":"Рубака","f":"Поджигатель","b":"Знаменосец","p":"Копейщик","d":"Головорез","g":"Гарт"}
for c in cards:
    i=c["id"]; f=c["fight"]; tier=int(c["tier"]); native=Path("resources/encounters")/(i+".tres")
    n=native.read_text() if f.get("native") and native.exists() else ""
    rows.append(dict(act="II",id=i,arena=i,title=c["title"],context=c.get("description",""),enemies=names(n,"enemy_names") if n else ", ".join(roles.get(x,x) for x in f.get("pattern","")),wave=names(n,"second_wave_names") if n else ", ".join(roles.get(x,x) for x in f.get("wave","")),hint=c.get("planning_hint","") or field(n,"formation_hint"),path=paths.get(i,fallback[tier]),source="resources/act2/southern_road_deck.json" if i!="act2_gart_xiii" else "scripts/core/act2_southern_road_run.gd"))
assert len([r for r in rows if r["act"]=="II"])==22, len(rows)
groups={}
for r in rows: groups.setdefault((r["act"],r["path"]),[]).append(r)
# Retain original production files once per unique plate. A shared plate is not a duplicate.
manifest=[]
for idx,((act,p),rs) in enumerate(groups.items(),1):
    dest=ROOT/("02_ACT_I" if act=="I" else "03_ACT_II")
    ident=f"{act}-{idx:02d}_{rs[0]['id']}"
    folder=dest/ident; folder.mkdir()
    data=Path(p).read_bytes()
    if p.endswith(".b64"): data=base64.b64decode(data)
    orig=folder/"original.webp"; orig.write_bytes(data)
    im=Image.open(orig).convert("RGB")
    im.save(folder/"arena.png")
    info={"asset_id":ident,"act":act,"source":p,"sha256":hashlib.sha256(data).hexdigest(),"size":list(im.size),"encounters":rs,"png":str((folder/"arena.png").relative_to(ROOT))}
    manifest.append(info)
    lines=[f"# {ident} — "+ " / ".join(r["title"] for r in rs),f"Источник: {p}",f"Размер: {im.width}×{im.height}; оригинал WebP, PNG — декодированная копия."]
    for r in rs:
        lines += [f"\n## {r['title']} ({r['id']})",r["context"],f"Противники: {r['enemies'] or 'не указаны в ресурсе'}",f"Вторая волна: {r['wave'] or 'не указана'}",f"Тактический контекст: {r['hint'] or 'см. описание встречи'}",f"Источник контекста: {r['source']}"]
    (folder/"CONTEXT.md").write_text("\n\n".join(lines),encoding="utf8")
(ROOT/"manifest.json").write_text(json.dumps({"revision":BASE,"encounter_count":len(rows),"unique_plate_count":len(manifest),"plates":manifest},ensure_ascii=False,indent=2),encoding="utf8")
with (ROOT/"ARENA_INDEX.csv").open("w",encoding="utf-8-sig",newline="") as out:
    writer=csv.DictWriter(out,fieldnames=["asset_id","act","id","title","arena","context","enemies","wave","hint","path","source"]); writer.writeheader()
    for a in manifest:
        for r in a["encounters"]: writer.writerow({"asset_id":a["asset_id"],**r})
# Supplementary native stills: historical, never represented as current-frame evidence.
historical=["docs/qa/living_arenas/black_crossing_prep_after.webp","docs/qa/living_arenas/firing_square_prep_after.webp","docs/qa/living_arenas/threadbare_theatre_prep_after.webp","docs/qa/living_arenas_v2/last_bell_prep_after.webp","docs/qa/living_arenas_v2/ossuary_gate_prep_after.webp","docs/qa/living_arenas_v3/iron_wall_wave_two.webp","docs/qa/living_arenas_v3/warden_live_phase_ii.webp"]
hist=[]
for p in historical:
    if Path(p).is_file():
        target=ROOT/"05_GAMEPLAY_SCREENSHOTS"/Path(p).name
        shutil.copyfile(p,target); hist.append(p)
(ROOT/"05_GAMEPLAY_SCREENSHOTS"/"README.md").write_text("Исторические нативные QA-кадры из репозитория; не подтверждение текущего HUD, масштаба или анимации. Не смешивать с актуальными чистыми фонами.\n\n"+"\n".join(hist),encoding="utf8")
# Explicitly include the Warden patch, as runtime removes the seated pose at reveal.
patch=Path("assets/pixel/battle/arenas/arena_redraw_v2/warden_empty_throne_patch.png")
if patch.exists():
    w=next(a for a in manifest if a["act"]=="I" and any(r["arena"]=="warden" for r in a["encounters"]))
    folder=(ROOT/w["png"]).parent
    im=Image.open(folder/"original.webp").convert("RGBA")
    p=Image.open(patch).convert("RGBA")
    im.paste(p,(487,0)); im.save(folder/"warden_empty_throne_runtime.png")
    with (folder/"CONTEXT.md").open("a",encoding="utf8") as f: f.write("\n\nДополнение: warden_empty_throne_runtime.png — реконструкция точной игровой замены участка трона (487,0), без HUD и персонажей; оригинал сохранён.")
brand=[
("Визуальная идентичность","Misdeal — dark-fantasy card-driven roguelike и компактный тактический автобатлер. Злой волшебник ведёт игру за проклятым столом. Герои: рыцарь, следопыт, маг. Важна цельность иллюстрированного средневекового мира, физичность карт, постановка боя и ясная игровая информация."),
("Акт I — проклятый замок","Холодный камень, готические формы, костяные мотивы, лунный свет и локальные свечи/огонь. Приглушённый цвет с отдельными оккультными акцентами. Разные места должны оставаться узнаваемыми, а не превращаться в одинаковый склеп."),
("Акт II — Южная дорога","Живой человеческий мир после войны: дезертиры, разбойники, жители и Гарт, а не скелеты. Золотая жатва — охра, дерево, низкий дневной свет; Красные паруса — речная медь и сине-зелёные отражения, локальный красный; Вольная ярмарка — тенты, медь и тёплые городские огни. Не обесцвечивать оба акта ради единства."),
("Рисунок и материалы","Dark illustrated medieval fantasy / pixel-art production plates, 1280×720, nearest filtering. Художественная стилизация важнее фотореализма: читаемые крупные массы, достоверные стыки, осмысленная фактура камня, дерева, ткани, железа, кости. Избегать случайной микродетали, муара, пластика, неуместного неона, бессмысленной симметрии и деталей, не служащих месту."),
("Свет и пространство","Один понятный ключевой источник и согласованные локальные источники. Физическая опора предметов, человеческий масштаб дверей/телег/ступеней, общий уровень пола. Тональный и детализационный приоритет у бойцов; фон не должен спорить с HUD. Не выдавать художественную дымку или перспективную стилизацию за ошибку без доказательства."),
("Бой и интерфейс","Оригинальная рамка 1280×720. Верх — Cinematic B: лёгкий градиент, золотой заголовок и живой текст без тяжёлых плит. Низ — прозрачный Command Ribbon A, тонкая бронза и бордовый старт; Objective & Action B. Движение и HUD проверять на реальных кадрах, не выводить из чистого фона. Сохранять чистую игровую плоскость и видимость силуэтов."),
("Карты и семантика","Физическая C: матовый угольно-коричневый материал, одна тонкая бронзовая линия, слои бумаги, живые шрифты. Заголовки золото, основной текст слоновая кость, польза — зелёный только для однозначного улучшения, цена/ущерб — красный, смешанный эффект — нейтральный. Не переносить цвета UI как строгий фильтр на иллюстрацию."),
("Граница оценки","Это внутренний рабочий брендбук, не новый утверждённый арт-дирекшн. Цветовые токены UI ниже документированы в DESIGN_SYSTEM; палитры окружения — ориентиры, не утверждённые HEX-коды. Коммерческие права на все исходники не закрыты; пакет для приватного анализа, не для публикации.")]
swatches=[("Charcoal","#211C19"),("Bronze","#806749"),("Gold edge","#C7A46E"),("Heading","#E8CB95"),("Body","#E5DBC4"),("Benefit","#B8D49A"),("Penalty","#F0A299"),("Disabled","#B7AA95"),("Paper edge","#30221A"),("Paper core","#8B6844"),("Paper seam","#493428")]
(ROOT/"01_BRANDBOOK.md").write_text("# MISDEAL — рабочий визуальный стандарт\n\nРевизия: "+BASE+"\n\n"+"\n\n".join("## "+h+"\n"+v for h,v in brand)+"\n\n## Документированные UI-токены\n"+"\n".join(f"- {n}: {c}" for n,c in swatches)+"\n\nИсточники: docs/CONCEPT.md, docs/DESIGN_SYSTEM.md, docs/DECISIONS.md, docs/ACT2_SOUTHERN_ROAD.md; scripts/battle/authored_backdrop.gd, scripts/dev/act2_deck_battle.gd.",encoding="utf8")
prompt="""# Независимый визуальный аудит MISDEAL
Ты — независимый senior game art director, environment artist и UX/QA reviewer. Оцени приложенные игровые арены Misdeal, не меняя файлы и не генерируя замен. Сначала прочитай брендбук и контекст, затем изучи каждое изображение отдельно и сравни оба акта. Не пытайся доказать происхождение картинки по её внешнему виду: выявляй наблюдаемые дефекты, которые воспринимаются как нейрослоп, дешёвая технодемка или небрежная ручная работа. Не используй прошлые оценки проекта. Не считай стилизацию дефектом без аргумента.

Для каждого asset_id и всех связанных encounter_id дай 10 оценок (0–10 или N/A): художественная цельность, соответствие стилю/эпохе, отсутствие видимых артефактов, перспектива/геометрия, масштаб/опоры, свет/тени, игровая читаемость, сюжетная достоверность, отличимость арены, коммерческий уровень отделки. Итог нормируй только по применимым критериям и явно отмечай число N/A. Не оценивай анимацию, контакт с землёй юнитов, интерфейс или реальную проходимость по одному чистому фону. Исторические кадры — только контекст, не текущая версия. Повторно используемый фон сам по себе допустим, проверяй соответствие каждому контексту.

На каждую проблему: точная область (x/y в % от 1280×720, или описанная зона), наблюдаемый факт, почему мешает игроку, степень P0/P1/P2/P3, уверенность, минимальное исправление, проверяемый критерий принятия, сохранить ли фон / локально поправить / перерисовать. P0 — блокирует игру/чтение, P1 — существенная видимая проблема, P2 — локальная, P3 — polish. Отмечай, когда данных недостаточно. Не придумывай детали, которых не видно. Не навязывай общую палитру обоим актам. Отдельно выдели сильные решения, которые нужно сохранить. Итог: таблица всех арен, топ системных проблем, очередь исправлений, список неоцениваемых без native 1x gameplay кадров свойств. Если лимит контекста не позволяет обработать всё, явно перечисли проверенные ID и остаток; не делай вид, что просмотрел все."""
(ROOT/"06_AUDIT_PROMPT.md").write_text(prompt,encoding="utf8")
(ROOT/"07_AUDIT_TEMPLATE.md").write_text("# Результаты\n\n| Asset ID | Encounter IDs | 10 критериев | Итог/100 | N/A | P0–P3 | Решение | Уверенность |\n|---|---|---|---:|---:|---|---|---|\n\n## Доказательные замечания\nID, область x/y %, факт, игровой эффект, приоритет, исправление, критерий принятия, уверенность.\n\n## Системные проблемы / Что сохранить / Очередь исправлений / Ограничения покрытия",encoding="utf8")
(ROOT/"00_README.md").write_text(f"# MISDEAL — Arena Visual Audit Kit 1.0\n\nСнимок main: {BASE} (04.12.2026). {len(manifest)} уникальных фонов, {len(rows)} боевых встреч, сгруппированных по реальному используемому файлу. Источник: текущие привязки GDScript и данные встреч, включая локальные утверждённые замены. Исключены альтернативы и rollback. PNG декодированы из оригиналов, не перерисованы. Исторические native QA кадры отдельно. Время и движение не проверялись. Не утверждает закрытие лицензионного gate.\n\nДля Claude: сначала 01_BRANDBOOK.pdf и 06_AUDIT_PROMPT.md, затем 04_ARENA_CATALOG.pdf или PNG партиями по 8–12 с CONTEXT.md; сохраняй ID и отдельно сверяй охват. Прошлые результаты аудита намеренно не включены. Внутреннее использование, без публичного распространения.",encoding="utf8")
fontpath="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
pdfmetrics.registerFont(TTFont("D",fontpath)); pdfmetrics.registerFont(TTFont("DB","/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"))
def page(c, label, n, W=900,H=680):
    c.setFillColor(HexColor("#211C19")); c.rect(0,0,W,H,fill=1,stroke=0)
    c.setFillColor(HexColor("#C7A46E")); c.rect(30,H-43,W-60,1,fill=1,stroke=0)
    c.setFont("DB",10); c.drawString(30,H-29,"MISDEAL  /  "+label)
    c.setFont("D",9); c.drawRightString(W-30,20,f"{BASE[:7]}  ·  {n:02d}")
def wrap(c,text,x,y,w,fs=11,lead=15,color="#E5DBC4",font="D"):
    c.setFillColor(HexColor(color)); c.setFont(font,fs)
    for paragraph in str(text).split("\n"):
        line=""
        for word in paragraph.split():
            if pdfmetrics.stringWidth((line+" "+word).strip(),font,fs)>w and line:
                c.drawString(x,y,line); y-=lead; line=word
            else: line=(line+" "+word).strip()
        if line: c.drawString(x,y,line); y-=lead
    return y
c=canvas.Canvas(str(ROOT/"01_BRANDBOOK.pdf"),pagesize=(900,680))
for n,sections in enumerate([brand[:3],brand[3:6],brand[6:]],1):
    page(c,"VISUAL IDENTITY",n); y=600
    for h,t in sections:
        y=wrap(c,h,40,y,820,20,26,"#E8CB95","DB"); y=wrap(c,t,40,y-5,820,13,19)-25
    if n==3:
        for i,(label,col) in enumerate(swatches):
            x=40+(i%4)*205; sy=y-(i//4)*61
            c.setFillColor(HexColor(col)); c.rect(x,sy-26,38,32,fill=1,stroke=0)
            wrap(c,label+" "+col,x+47,sy-5,155,10,13)
    c.showPage()
c.save()
c=canvas.Canvas(str(ROOT/"04_ARENA_CATALOG.pdf"),pagesize=(900,680))
for i,a in enumerate(manifest,1):
    page(c,"ARENA CATALOG / ACT "+a["act"],i)
    y=wrap(c,a["asset_id"]+"  ·  "+" / ".join(r["title"] for r in a["encounters"]),30,610,840,16,21,"#E8CB95","DB")
    img=Image.open(ROOT/a["png"]).convert("RGB")
    # Visual review derivative, source PNG included separately.
    from reportlab.lib.utils import ImageReader
    maxheight=362
    ww=min(840,maxheight*img.width/img.height); hh=ww*img.height/img.width
    c.drawImage(ImageReader(img),30,y-hh-2,width=ww,height=hh,mask="auto")
    y-=hh+20
    for r in a["encounters"]:
        if y<64: c.showPage(); page(c,"ARENA CATALOG / CONTEXT",i); y=610
        y=wrap(c,r["title"]+" · "+r["id"],30,y,840,12,15,"#E8CB95","DB")
        y=wrap(c,r["context"],30,y-2,840,10,13)
        y=wrap(c,"Противники: "+r["enemies"]+("; резерв: "+r["wave"] if r["wave"] else ""),30,y,840,10,13)-7
    c.showPage()
c.save()
print(json.dumps({"revision":BASE,"plates":len(manifest),"encounters":len(rows),"historical_stills":len(hist),"act_counts":{a:sum(x["act"]==a for x in manifest) for a in ["I","II"]}},ensure_ascii=False))
