from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_LEFT
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import mm
from reportlab.platypus import (
    BaseDocTemplate,
    Frame,
    PageBreak,
    PageTemplate,
    Paragraph,
    Spacer,
    Table,
    TableStyle,
)
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont


OUT = Path(__file__).resolve().parent / "DATA3404_Final_Exam_Cheatsheet_A4_Double_Sided.pdf"


def register_fonts():
    fonts = {
        "Narrow": r"C:\Windows\Fonts\ARIALN.TTF",
        "NarrowBold": r"C:\Windows\Fonts\ARIALNB.TTF",
        "NarrowItalic": r"C:\Windows\Fonts\ARIALNI.TTF",
        "Mono": r"C:\Windows\Fonts\consola.ttf",
        "MonoBold": r"C:\Windows\Fonts\consolab.ttf",
        "Sym": r"C:\Windows\Fonts\seguisym.ttf",
    }
    for name, path in fonts.items():
        pdfmetrics.registerFont(TTFont(name, path))


register_fonts()

PAGE_W, PAGE_H = landscape(A4)
MARGIN = 6.5 * mm
GAP = 3.0 * mm
TOP = 10.5 * mm
BOTTOM = 5.8 * mm
COLS = 4
COL_W = (PAGE_W - 2 * MARGIN - (COLS - 1) * GAP) / COLS
COL_H = PAGE_H - TOP - BOTTOM

ACCENT = colors.HexColor("#0B5CAD")
GREEN = colors.HexColor("#187A3B")
ORANGE = colors.HexColor("#B65300")
PURPLE = colors.HexColor("#6A3FA0")
RED = colors.HexColor("#B42318")
TEAL = colors.HexColor("#007C89")
SLATE = colors.HexColor("#263238")
PALE_BLUE = colors.HexColor("#EAF3FF")
PALE_GREEN = colors.HexColor("#EAF8EF")
PALE_ORANGE = colors.HexColor("#FFF3E6")
PALE_PURPLE = colors.HexColor("#F2EDFF")
PALE_RED = colors.HexColor("#FFECEC")
PALE_TEAL = colors.HexColor("#E7F8FA")
LIGHT_GRID = colors.HexColor("#C9D3DF")


styles = getSampleStyleSheet()
styles.add(
    ParagraphStyle(
        "Tiny",
        fontName="Narrow",
        fontSize=4.55,
        leading=5.05,
        textColor=colors.black,
        spaceAfter=0.25,
        alignment=TA_LEFT,
    )
)
styles.add(
    ParagraphStyle(
        "TinyTight",
        fontName="Narrow",
        fontSize=4.25,
        leading=4.7,
        textColor=colors.black,
        spaceAfter=0.0,
        alignment=TA_LEFT,
    )
)
styles.add(
    ParagraphStyle(
        "CheatCode",
        fontName="Mono",
        fontSize=4.25,
        leading=4.9,
        backColor=colors.HexColor("#F6F8FA"),
        borderPadding=(1, 1, 1, 1),
        spaceAfter=0.5,
    )
)
styles.add(
    ParagraphStyle(
        "Section",
        fontName="NarrowBold",
        fontSize=6.2,
        leading=6.8,
        textColor=colors.white,
        alignment=TA_CENTER,
        spaceBefore=1.0,
        spaceAfter=1.0,
    )
)
styles.add(
    ParagraphStyle(
        "Sub",
        fontName="NarrowBold",
        fontSize=5.25,
        leading=5.75,
        textColor=SLATE,
        spaceBefore=0.8,
        spaceAfter=0.3,
    )
)
styles.add(
    ParagraphStyle(
        "CheatTitle",
        fontName="NarrowBold",
        fontSize=8.2,
        leading=8.8,
        textColor=colors.white,
        alignment=TA_CENTER,
    )
)
styles.add(
    ParagraphStyle(
        "Warn",
        fontName="NarrowBold",
        fontSize=4.55,
        leading=5.0,
        textColor=RED,
        spaceAfter=0.2,
    )
)


def esc(s: str) -> str:
    return (
        s.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
    )


def P(text, style="Tiny"):
    return Paragraph(text, styles[style])


def C(text):
    return Paragraph(esc(text), styles["CheatCode"])


def section(title, color=ACCENT):
    return Table(
        [[Paragraph(title, styles["Section"])]],
        colWidths=[COL_W],
        style=[
            ("BACKGROUND", (0, 0), (-1, -1), color),
            ("BOX", (0, 0), (-1, -1), 0.25, color),
            ("LEFTPADDING", (0, 0), (-1, -1), 1.2),
            ("RIGHTPADDING", (0, 0), (-1, -1), 1.2),
            ("TOPPADDING", (0, 0), (-1, -1), 1.1),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 1.1),
        ],
    )


def sub(title):
    return P(f"<b>{esc(title)}</b>", "Sub")


def bullet(text, color=ACCENT):
    return P(f"<font color='{color.hexval()}'><b>■</b></font> {text}")


def mini_table(data, widths=None, bg=PALE_BLUE, font_size=4.2, leading=4.55):
    if widths is None:
        widths = [1] * len(data[0])
    total = sum(widths)
    col_widths = [COL_W * w / total for w in widths]
    cell_style = ParagraphStyle(
        "Cell",
        fontName="Narrow",
        fontSize=font_size,
        leading=leading,
        textColor=colors.black,
    )
    head_style = ParagraphStyle(
        "HeadCell",
        fontName="NarrowBold",
        fontSize=font_size,
        leading=leading,
        textColor=colors.white,
    )
    rows = []
    for r, row in enumerate(data):
        style = head_style if r == 0 else cell_style
        rows.append([Paragraph(str(x), style) for x in row])
    t = Table(rows, colWidths=col_widths, repeatRows=1, hAlign="LEFT")
    t.setStyle(
        TableStyle(
            [
                ("BACKGROUND", (0, 0), (-1, 0), ACCENT),
                ("BACKGROUND", (0, 1), (-1, -1), bg),
                ("GRID", (0, 0), (-1, -1), 0.18, LIGHT_GRID),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("LEFTPADDING", (0, 0), (-1, -1), 1.0),
                ("RIGHTPADDING", (0, 0), (-1, -1), 1.0),
                ("TOPPADDING", (0, 0), (-1, -1), 0.6),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 0.6),
            ]
        )
    )
    return t


def header(canvas, doc):
    canvas.saveState()
    canvas.setFillColor(SLATE)
    canvas.rect(0, PAGE_H - 9.0 * mm, PAGE_W, 9.0 * mm, fill=1, stroke=0)
    canvas.setFont("NarrowBold", 8.3)
    title = "DATA3404 Final Exam Cheat Sheet - A4 double-sided"
    side = "Side 1: storage, indexing, execution, relational algebra" if doc.page == 1 else "Side 2: distributed, platforms, streams, NoSQL"
    canvas.setFillColor(colors.white)
    canvas.drawCentredString(PAGE_W / 2, PAGE_H - 5.8 * mm, f"{title}  |  {side}")
    canvas.setFont("Narrow", 4.4)
    canvas.drawRightString(PAGE_W - MARGIN, PAGE_H - 5.8 * mm, f"p.{doc.page}/2")
    canvas.restoreState()


def build_doc():
    frames = []
    for i in range(COLS):
        x = MARGIN + i * (COL_W + GAP)
        frames.append(Frame(x, BOTTOM, COL_W, COL_H, leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0))
    doc = BaseDocTemplate(
        str(OUT),
        pagesize=landscape(A4),
        leftMargin=MARGIN,
        rightMargin=MARGIN,
        topMargin=TOP,
        bottomMargin=BOTTOM,
        showBoundary=0,
    )
    doc.addPageTemplates([PageTemplate(id="FourCol", frames=frames, onPage=header)])
    story = []

    # ---------------- SIDE 1 ----------------
    story += [
        section("EXAM ANSWER PATTERN", RED),
        P("<b><font color='#B42318'>Use this in long answers:</font></b> define technique -> link to workload -> cost benefit -> trade-off -> reject alternative."),
        mini_table([
            ["Keyword", "Write"],
            ["= predicate", "hash or B+; decide by selectivity"],
            ["range/order", "B+ tree / sorted / clustered"],
            ["many rows", "scan may beat unclustered index"],
            ["small side join", "broadcast or index NLJ"],
            ["large equi-join", "hash/shuffle join"],
            ["network partition", "CAP: choose C or A if P"],
        ], [1.15, 2.15], PALE_RED),
        section("STORAGE + BUFFER", ACCENT),
        P("<b>Core cost:</b> page I/O. DBMS works because RAM is fast, disk/SSD is slower, and pages are fixed-size transfer units."),
        C("record = header + attr-offsets + non-null attrs\nusable = page - pageHeader\nrecords/page = floor(usable/(record+slot))\npages = ceil(N/recordsPerPage)"),
        mini_table([
            ["Concept", "Exam line"],
            ["Slotted page", "(PageID,SlotID) stable; slot stores byte offset; record can move."],
            ["Buffer mgr", "Caches pages; pin/unpin; dirty pages; replacement."],
            ["CLOCK", "bit=1 gets second chance; bit=0 evict."],
            ["GCLOCK", "counter increments on hit; frequent pages survive."],
            ["SSD vs HDD", "SSD faster + random less bad, but RAM gap remains; append/log designs help."],
        ], [0.9, 2.25], PALE_BLUE),
        mini_table([
            ["Layout", "Use", "Trade-off"],
            ["Heap", "full scan, insert-heavy", "no predicate order"],
            ["Sorted", "predicate on sort attr", "updates costly"],
            ["Row store", "OLTP/full rows", "reads unused cols"],
            ["Column", "OLAP few cols", "row reconstruction"],
            ["PAX", "hybrid page mini-cols", "more complex"],
        ], [0.75, 1.2, 1.25], PALE_BLUE, 4.05, 4.45),
        P("<b>Sample:</b> min city record = 10 + 4*2 + 4 + 0 + 3 = <b>25B</b>; max = 10 + 4*2 + 4 + 80 + 3 + 4 = <b>109B</b>."),
        mini_table([
            ["Access path", "Cost intuition"],
            ["Heap, non-unique predicate", "usually full scan because matches can be anywhere"],
            ["Heap, unique equality", "average half scan if no index and can stop"],
            ["Sorted by predicate attr", "binary search to first page + scan nearby matches"],
            ["Sorted by other attr", "no help; scan like heap"],
            ["Column store scan", "read only needed columns; compression helps"],
            ["Row store point lookup", "fetch whole tuple efficiently"],
        ], [0.95, 2.15], PALE_BLUE, 4.0, 4.35),
        P("<b>Slotted page why:</b> variable-length rows/NULLs/deletes can move bytes inside page; external references stay stable through slot indirection."),
        P("<b>Large records:</b> if row bigger than page, DBMS may compress/out-of-line store large attrs (PostgreSQL TOAST idea)."),
        P("<b>Buffer replacement trace:</b> on miss choose empty frame or victim; victim cannot be pinned; dirty victim must be written. CLOCK hit may leave hand; GCLOCK hit increments counter."),
        section("INDEXES: CHOOSE BY WORKLOAD", GREEN),
        mini_table([
            ["Index", "Best for", "Bad/trade-off"],
            ["B+ tree", "equality, range, ORDER BY, joins", "maintenance; unclustered range can random-I/O"],
            ["Hash", "equality key lookup", "no range/order; skew/collisions"],
            ["Bitmap", "low-cardinality OLAP; AND/OR", "updates/high cardinality"],
            ["LSM tree", "write-heavy KV; SSD append", "compaction + read amplification"],
            ["Covering", "index-only scan", "larger index"],
            ["Clustered", "range locality", "only one physical order"],
        ], [0.82, 1.28, 1.32], PALE_GREEN, 4.0, 4.35),
        P("<b>Composite B+ tree rule:</b> equality first, then group/sort, range last. Example <i>floor=10 AND budget&lt;15000</i> -> <b>(floor,budget)</b>; if index-only output <i>did</i>, use <b>(floor,budget,did)</b>."),
        P("<b>Unclustered trap:</b> if many rows match, each entry may fetch a different data page, so sequential scan can be cheaper."),
        mini_table([
            ["Class", "Meaning"],
            ["Primary/main", "data file organised by key; at most one"],
            ["Secondary", "separate pointer structure; many possible"],
            ["Dense", "one entry per record; needed for unclustered"],
            ["Sparse", "one entry per page/range; needs sorted/clustered data"],
            ["Unique", "no duplicates; better selectivity"],
        ], [0.95, 2.25], PALE_GREEN),
        mini_table([
            ["Hashing", "Overflow/growth"],
            ["Static", "fixed buckets; overflow chains hurt"],
            ["Extendible", "directory uses global depth; split bucket; maybe double directory"],
            ["Linear", "split pointer grows one bucket at a time"],
        ], [0.9, 2.3], PALE_GREEN),
        P("<b>Bitmap template:</b> Sex=M AND Rating&lt;4 => (R1 OR R2 OR R3) AND M; count 1-bits."),
        P("<b>Sample index threshold:</b> B+ cost 2+x+100x &lt; 2000 => x=19, so v=150000-1900=<b>148100</b>. Use index only when selective."),
        mini_table([
            ["B+ tree thing", "Remember"],
            ["Range search", "descend once to first leaf, then scan linked leaves"],
            ["Leaf split", "copy up first key of new right leaf"],
            ["Internal split", "push up middle key"],
            ["Root split", "tree height grows by one"],
            ["Height", "depends on fanout and fill; state height convention"],
            ["Order d", "leaf/internal entries d..2d; children d+1..2d+1"],
        ], [0.9, 2.25], PALE_GREEN, 4.0, 4.35),
        C("B+ height quick:\nmin leaf pages=ceil(N/(2d)); fanout=2d+1\nmax leaf pages=ceil(N/d); fanout=d+1\nExample d=50, N=800k entries: min leaves=8000; h≈ceil(log_101 8000)=2 edges"),
        mini_table([
            ["Postgres/assignment index", "Use"],
            ["B-tree date/id/FK", "range, equality, join keys"],
            ["GIN array", "amenities @> ARRAY['Wifi']"],
            ["trigram GIN", "ILIKE '%great place%' text candidates"],
            ["partial index", "only rows satisfying WHERE clause"],
            ["ANALYZE", "refresh stats so optimiser can choose plan"],
        ], [0.95, 2.2], PALE_GREEN, 4.0, 4.35),
        P("<b>Index-only scan:</b> index contains all output attrs, so avoid heap fetch. But bigger index and update cost."),
        P("<b>Fair index justification:</b> mention workload frequency, selectivity, table size, clustering, updates, storage, and whether query is read-heavy."),
        section("EXTERNAL SORT + JOINS", ORANGE),
        C("External sort: R=ceil(N/B); fan-in=B-1\nmergePasses=ceil(log_(B-1)(R))\ntotal I/O = 2N*(mergePasses+1)\ntwo-pass iff ceil(N/B) <= B-1"),
        P("<b>Sample:</b> N=250000, B=250 -> R=1000; passes=ceil(log_249 1000)=2; I/O=2*250000*3=<b>1,500,000</b>."),
        mini_table([
            ["Join", "Cost idea", "Use when"],
            ["Simple NLJ", "bR + |R|*bS", "tiny outer / baseline"],
            ["BNLJ", "bR + ceil(bR/(M-2))*bS", "no index; smaller pages outer"],
            ["Index NLJ", "bOuter + |Outer|*c", "small outer + inner index"],
            ["Merge", "bR+bS if sorted", "already sorted"],
            ["Sort-merge", "sortR+sortS+bR+bS", "sorting acceptable/useful"],
            ["Hash", "3*(bR+bS)", "large unsorted equi-join"],
        ], [0.72, 1.28, 1.25], PALE_ORANGE, 3.95, 4.3),
        P("<b>Internal vs external:</b> internal fits in RAM; external spills partitions/runs to disk. Hash joins need equality; merge joins need sorted input."),
        P("<b>Worked join:</b> R=800p, |R|=20k; S=1500p, |S|=45k; M=22. BNLJ R outer = 800+ceil(800/20)*1500=<b>60,800</b>. Hash=3*(800+1500)=<b>6,900</b>. Sorted merge=<b>2,300</b>."),
        mini_table([
            ["When keyword appears", "Write this"],
            ["ORDER BY", "sort or index order; top-k can stop early"],
            ["GROUP BY", "hash/sort aggregate; Spark may shuffle by key"],
            ["DISTINCT", "sort or hash duplicate elimination"],
            ["Equi-join", "hash join possible; shuffle by key distributed"],
            ["Non-equi join", "merge or nested-loop; distributed fragment-replicate"],
            ["Already sorted", "merge join cheap; avoid sort cost"],
            ["Small outer + index", "index nested-loop can win"],
        ], [1.0, 2.1], PALE_ORANGE, 4.0, 4.35),
        mini_table([
            ["Pipeline", "Materialise"],
            ["passes tuples directly", "write/read intermediate result"],
            ["less I/O; good if consumed once", "good if reused or blocking boundary"],
            ["can use M-1 in some BNLJ conventions", "often reserve output buffer M-2"],
        ], [1.55, 1.55], PALE_ORANGE, 4.0, 4.35),
        C("Materialisation example:\njoin output tuples=250k, tuple=76B, page=4000B\npages=ceil(250000/floor(4000/76))=4808\nextra I/O=write 4808 + read 4808"),
        section("RELATIONAL ALGEBRA + OPTIMISATION", PURPLE),
        mini_table([
            ["Symbol", "SQL meaning", "How to use"],
            ["π attrs(R)", "SELECT attrs", "outermost final columns"],
            ["σ cond(R)", "WHERE filter", "push single-table filters down"],
            ["R × S", "FROM R,S raw pairs", "logical but huge"],
            ["R ⋈θ S", "JOIN ON θ", "replace σθ(R×S)"],
            ["ρ new/old(R)", "alias/rename", "disambiguate duplicate id attrs"],
        ], [0.75, 1.05, 1.35], PALE_PURPLE, 4.0, 4.35),
        P("<b>How to develop RA from SQL:</b> 1 list relations/aliases; 2 rename duplicate attrs; 3 FROM -> × or joins; 4 WHERE split into join predicates vs single-table filters; 5 push filters early; 6 outer π for SELECT columns."),
        C("SQL example:\nSELECT e.name,b.building FROM Employee e,Dept d,Building b\nWHERE e.dept_id=d.id AND d.bldg_id=b.id AND e.sal>10000"),
        P("<font color='#6A3FA0'><b>E1 raw:</b></font> π<sub>name,building</sub>(σ<sub>dept_id=did ∧ bldg_id=bid ∧ sal&gt;10K</sub>(Employee × ρ<sub>did/id</sub>(Dept) × ρ<sub>bid/id</sub>(Building)))"),
        P("<font color='#6A3FA0'><b>E2 joins:</b></font> π<sub>name,building</sub>(σ<sub>sal&gt;10K</sub>(Employee ⋈<sub>dept_id=did</sub>(ρ<sub>did/id</sub>(Dept) ⋈<sub>bldg_id=bid</sub> ρ<sub>bid/id</sub>(Building))))"),
        P("<font color='#6A3FA0'><b>E3 pushdown:</b></font> π<sub>name,building</sub>((σ<sub>sal&gt;10K</sub>(Employee) ⋈<sub>dept_id=did</sub> ρ<sub>did/id</sub>(Dept)) ⋈<sub>bldg_id=bid</sub> ρ<sub>bid/id</sub>(Building))"),
        mini_table([
            ["Optimise", "Reason"],
            ["push σ early", "fewer tuples before join"],
            ["push π early", "narrow tuples"],
            ["join selective/small first", "smaller intermediate"],
            ["avoid blind sort", "sort only if ORDER/GROUP/merge needs it"],
            ["left-deep", "pipeline friendly; smaller search space"],
        ], [1.0, 2.15], PALE_PURPLE),
        mini_table([
            ["SQL pattern", "RA development"],
            ["SELECT a,b", "outer π_a,b"],
            ["FROM R r, S s", "R × S first, then convert to joins"],
            ["WHERE r.x=s.x", "join predicate: R ⋈_x=x S"],
            ["WHERE r.a>5", "selection on R: σ_a>5(R), push down"],
            ["same attr names", "ρ new/old before join"],
            ["JOIN ... ON", "already indicates ⋈ condition"],
            ["GROUP/ORDER", "not core basic RA in this exam unless extended; discuss physical agg/sort"],
        ], [1.0, 2.15], PALE_PURPLE, 4.0, 4.35),
        P("<b>Cross product warning:</b> SQL comma-FROM is logically cross product plus selection, but physical plan should avoid materialising huge R×S."),
        P("<b>Left-deep tree:</b> each join's left child can be previous join result; right child base relation. Optimiser likes it because plan search is smaller and pipelining/index NLJ are natural."),
        mini_table([
            ["Logical", "Physical"],
            ["same result, algebra rewrite", "actual algorithm/access path"],
            ["σ pushdown, join reorder", "seq scan/index scan/hash join/sort"],
            ["uses equivalence rules", "uses cost estimates + stats"],
        ], [1.1, 2.05], PALE_PURPLE, 4.0, 4.35),
        mini_table([
            ["Statistic", "Used for"],
            ["tuples/pages", "scan/join size"],
            ["distinct values", "equality selectivity"],
            ["histograms", "range selectivity"],
            ["index height", "lookup cost"],
            ["clustering", "random vs sequential I/O"],
        ], [1.0, 2.15], PALE_PURPLE),
        P("<b>EXPLAIN:</b> Seq Scan=whole table; Index Scan=ordered/key access; Bitmap Heap=idx candidates+heap recheck; Hash/Merge/Nested Loop joins; Sort; Limit. Compare estimated vs actual rows + buffers."),
        P("<b>ORDER BY LIMIT trick:</b> bad plan joins/sorts huge result then LIMIT; better use index to get top-k first then join only k rows."),
        P("<b>CTE exam wording:</b> a WITH query can still be one SQL statement; optimiser may inline/materialise depending on system/version and query."),
        P("<b>Cost-based optimisation:</b> generate alternative physical plans, estimate cost using stats, choose lowest estimated cost. Heuristics improve search but do not replace costing."),
        PageBreak(),
    ]

    # ---------------- SIDE 2 ----------------
    story += [
        section("DISTRIBUTED DATA + CAP", ACCENT),
        P("<b>Shared-nothing scale-out:</b> each node owns CPU/RAM/disk; scales well but remote movement is costly. Main new cost = <b>network/shuffle</b>."),
        mini_table([
            ["CAP", "Meaning / exam line"],
            ["C consistency", "read sees latest agreed value"],
            ["A availability", "every request gets a response"],
            ["P partition tolerance", "keeps going under network split"],
            ["Key line", "If P required during partition, choose C or A compromise"],
        ], [0.7, 2.45], PALE_BLUE),
        mini_table([
            ["Design", "Use", "Trade-off"],
            ["Horizontal", "split rows; WHERE pruning", "skew/hot partitions"],
            ["Vertical", "split columns; skip attrs", "reconstruction joins"],
            ["Range", "range predicates/order", "skew hot ranges"],
            ["Hash", "equality/balanced equi-join", "bad range locality"],
            ["Round-robin", "parallel full scans", "no predicate locality"],
            ["Co-partition", "local joins by same key+method", "only chosen equi-join path"],
        ], [0.83, 1.22, 1.2], PALE_BLUE, 3.95, 4.25),
        mini_table([
            ["Replication", "Good", "Cost"],
            ["Sync/eager", "strong consistency", "slow writes; less available"],
            ["Async/lazy", "fast writes/read scale", "stale replicas"],
            ["Primary-copy", "simple conflict control", "primary bottleneck"],
            ["Update-anywhere", "flexible local writes", "conflict resolution"],
        ], [0.9, 1.1, 1.15], PALE_BLUE, 4.0, 4.35),
        P("<b>HDFS:</b> files split into large blocks (lecture: 64MB), replicated (default 3). NameNode=metadata; DataNodes=data. Client asks NameNode then reads nearest DataNode. Good for large append/read-many batch files; not rich DB queries."),
        P("<b>Distributed data independence:</b> user should not need to know where data is located."),
        mini_table([
            ["Scenario", "Design answer"],
            ["WHERE state=:x", "horizontal/range/list partition by state"],
            ["only few columns", "vertical partition or columnar format"],
            ["frequent Stations ⋈ Measurements on stationId", "co-partition both on stationId same hash/range"],
            ["point lookup by tfn", "hash partition on tfn"],
            ["salary range", "range partition on salary"],
            ["read-heavy stable ref data", "replicate; maybe broadcast/cache"],
            ["update-heavy", "low replication; primary-copy or partition ownership"],
        ], [0.95, 2.15], PALE_BLUE, 4.0, 4.35),
        P("<b>CAP examples:</b> CP rejects/stalls some operations to stay consistent; AP replies despite partition but may be stale/divergent; CA only realistic if no network partition concern."),
        P("<b>MongoDB distributed:</b> sharding partitions collections; replica sets use async primary-copy; reads from secondaries may be stale."),
        section("DISTRIBUTED JOINS", ORANGE),
        P("<b>Always ask:</b> where is data now? what must move so matching tuples meet? communication can dominate."),
        mini_table([
            ["Strategy", "Use when", "Movement"],
            ["Local ref table", "small stable S copied everywhere", "no per-query S move"],
            ["Broadcast", "one side tiny after filter", "copy small side to all nodes"],
            ["Shuffle/hash", "both large equi-join", "move both by join key"],
            ["Fragment-replicate", "non-equi/general join", "grid replication; costly"],
            ["Already co-partitioned", "same join key+method", "local joins only"],
        ], [0.92, 1.25, 1.05], PALE_ORANGE, 3.95, 4.3),
        C("Central BNLJ choose smaller outer:\nR=45000p, S=450p, B=46 => S outer:\n450 + ceil(450/45)*45000 = 450,450\nBroadcast 1% S over 9 nodes: S'=5p, move=45000+9*5=45,045\nShuffle both: move=45000+450=45,450\nFragment 3x3: move=3*(45000+450)=136,350"),
        mini_table([
            ["Existing placement", "Best thinking"],
            ["R partitioned, S replicated", "local reference table join"],
            ["R/S partitioned differently", "may need shuffle by join key"],
            ["both same hash/range on join key", "local joins; no redistribution"],
            ["range partitioned by salary, query salary range", "send query only to overlapping sites"],
            ["small table filtered to 1%", "filter first, broadcast filtered result"],
        ], [1.1, 2.05], PALE_ORANGE, 4.0, 4.35),
        P("<b>Distributed optimiser:</b> centralised costs plus communication, site autonomy, skew, and local algorithms. Reduce network movement before polishing local join cost."),
        section("BATCH / DATAFLOW PLATFORMS", GREEN),
        mini_table([
            ["Platform/file", "What it does", "Use / advantage"],
            ["PostgreSQL", "RDBMS: SQL, indexes, ACID", "selective indexed queries, joins, integrity"],
            ["HDFS", "distributed block file system", "huge files, fault-tolerant batch storage"],
            ["MapReduce", "map -> shuffle/sort -> reduce", "large batch scans; materialises; low-level"],
            ["Spark", "distributed DataFrame/RDD engine", "batch ETL, SQL analytics, ML; lazy plans"],
            ["Databricks", "managed Spark + notebooks + Photon/Delta", "practical Spark workflows/query profiles"],
            ["Flink", "pipelined dataflow engine", "low-latency/stateful streaming; also batch"],
            ["Kafka", "durable pub/sub log", "event ingestion/replay, not the processor"],
        ], [0.82, 1.22, 1.25], PALE_GREEN, 3.85, 4.25),
        mini_table([
            ["Spark concept", "Exam line"],
            ["Transformation", "select/filter/groupBy/join/orderBy define plan"],
            ["Action", "show/display/count/collect/write triggers execution"],
            ["Lazy eval", "optimise whole plan; lineage recomputes lost partitions"],
            ["Exchange", "shuffle: same key must meet; expensive"],
            ["PartitionFilters", "skip files/folders before scan"],
            ["DataFilters", "filter rows after reading files"],
            ["Delta/Parquet", "columnar + metadata; skip unused cols; faster than CSV repeats"],
        ], [0.9, 2.35], PALE_GREEN, 4.0, 4.35),
        mini_table([
            ["Spark physical keyword", "Meaning"],
            ["FileScan csv/parquet", "read source files"],
            ["Project", "SELECT/compute columns"],
            ["Filter", "WHERE/filter"],
            ["HashAggregate", "GROUP BY/count/sum; often partial+final"],
            ["Exchange", "shuffle/repartition by key"],
            ["BroadcastHashJoin", "small side copied to workers"],
            ["SortMergeJoin", "shuffle/sort both then merge"],
            ["TakeOrdered/TopK", "ORDER BY ... LIMIT"],
            ["AdaptiveSparkPlan", "AQE can adjust using runtime stats"],
        ], [0.95, 2.2], PALE_GREEN, 3.95, 4.25),
        C("Spark SQL/PySpark mapping:\nFROM -> spark.table/read\nWHERE -> filter\nSELECT -> select\nGROUP BY -> groupBy().agg(count/sum)\nORDER BY -> orderBy\nLIMIT -> limit\nAction -> show/display/count/collect/write"),
        mini_table([
            ["Storage format", "Exam point"],
            ["CSV", "row-oriented text; parse cost; no column pruning metadata"],
            ["Parquet", "columnar; skip unused columns; compression"],
            ["Delta", "Parquet + transaction log/table metadata; good repeated analytics"],
            ["Partitioned table", "predicate on partition columns -> PartitionFilters"],
            ["Non-partition attr filter", "DataFilters; still reads matching files first"],
        ], [0.95, 2.2], PALE_GREEN, 4.0, 4.35),
        mini_table([
            ["Spark/Flink", "Difference"],
            ["Spark", "stage-based distributed analytics; SQL/DataFrame; streaming often micro-batch"],
            ["Flink", "pipelined operators; strong event-time/stateful low-latency streams"],
            ["Both", "dataflow plans; joins/groupBy need data movement"],
        ], [0.8, 2.35], PALE_GREEN),
        P("<b>MapReduce vs DBMS:</b> DBMS can use local indexes, different subqueries per site, pipelining. MR usually scans files, same map/reduce across nodes, materialises between phases."),
        P("<b>Flink operator relation:</b> Flink transformation usually logical operator (join/map/filter) without fixed local algorithm; DBMS physical operator often names algorithm (hash join, merge join)."),
        mini_table([
            ["MapReduce step", "What happens"],
            ["Map", "parallel stateless extraction -> key/value pairs"],
            ["Shuffle/sort", "group all same keys; materialised data movement"],
            ["Reduce", "aggregate list for each key"],
            ["Combiner", "optional local pre-aggregation to reduce shuffle"],
        ], [0.95, 2.2], PALE_GREEN, 4.0, 4.35),
        section("STREAM PROCESSING + KAFKA", TEAL),
        mini_table([
            ["Dimension", "DBMS/batch", "DSMS/stream"],
            ["Data", "bounded stored relations", "unbounded event sequence"],
            ["Query", "one-time/transient", "continuous/persistent"],
            ["Answer", "exact over stored data", "windowed/incremental/approx"],
            ["Eval", "arbitrary over finite input", "one-pass/stateful"],
            ["Time", "query/data at rest", "event/ingest/process time"],
        ], [0.8, 1.18, 1.18], PALE_TEAL, 3.95, 4.25),
        mini_table([
            ["Kafka term", "Meaning"],
            ["topic", "named stream/feed"],
            ["partition", "ordered append-only log segment"],
            ["consumer group", "one consumer instance handles each record per group"],
            ["offset", "position for replay"],
            ["QoS", "at-most once loses; at-least once duplicates; exactly once hard"],
        ], [0.86, 2.25], PALE_TEAL),
        mini_table([
            ["Stream concept", "Use"],
            ["Window", "finite relation from infinite stream"],
            ["Tumbling", "fixed non-overlap"],
            ["Sliding", "overlap rolling result"],
            ["Session", "variable inactivity-separated"],
            ["Event time", "when event happened"],
            ["Watermark", "event-time progress; close windows; handle late/out-of-order"],
            ["Stream-table join", "enrichment with reference data"],
            ["Stream-stream join", "windowed join; bound state"],
        ], [0.85, 2.3], PALE_TEAL, 4.0, 4.35),
        mini_table([
            ["When asked...", "Answer"],
            ["fraud within seconds", "stream processing; low latency, unbounded events"],
            ["nightly sales report", "batch; bounded data and latency okay"],
            ["Kafka role", "durable pub/sub log; decouples producers/consumers; replay"],
            ["Flink role", "stateful continuous processor; windows, event time, watermarks"],
            ["Spark Streaming", "micro-batches/DStreams; integrates Spark ecosystem"],
            ["stateful op", "needs retained state + recovery/checkpoint"],
        ], [1.0, 2.15], PALE_TEAL, 4.0, 4.35),
        P("<b>Watermark trade-off:</b> aggressive watermark lowers latency but drops/side-outputs more late events; conservative watermark waits longer and keeps more state."),
        P("<b>Symmetric stream hash join:</b> keep hash table for each stream; on R arrival build R and probe S; on S arrival build S and probe R. Window bounds state."),
        section("NoSQL + CAP EXAMPLES", PURPLE),
        mini_table([
            ["System/type", "Model / fit", "Main trade-off"],
            ["Dynamo-style KV", "Key -> opaque value; cart/session/shopping cart; high availability.", "AP/eventual consistency, conflict/version handling."],
            ["Cassandra", "Distributed wide-column; high write throughput, query-driven schema.", "Tunable consistency; limited ad-hoc joins/queries."],
            ["HBase", "Sorted sparse wide-column over HDFS; row-key/range, time-versioned cells.", "CP-style; key design crucial; no rich relational joins."],
            ["MongoDB", "Document store; nested profiles/catalogues/content.", "Embed vs reference; duplication and update trade-offs."],
            ["RocksDB", "Embedded LSM key-value engine; write-heavy local state.", "Compaction/read amplification; not a distributed DB alone."],
        ], [0.8, 1.35, 1.2], PALE_PURPLE, 3.8, 4.2),
        P("<b>RDBMS vs MongoDB:</b> PostgreSQL = fixed schema, SQL, joins, constraints, ACID. MongoDB = flexible JSON docs, nested fields, indexes, aggregation; good when app fetches whole nested object."),
        P("<b>Dynamo:</b> consistent hashing ring, virtual nodes, N replicas, quorum R/W with R+W>N, vector clocks, eventual consistency. Great for always-writable key access; bad for ad-hoc SQL/multi-key txns."),
        P("<b>HBase:</b> (row-key,column,timestamp)->byte[]; sparse rows, column families, RegionServers, HDFS storage. Choose row key carefully."),
        P("<b>RocksDB/LSM:</b> memtable+WAL -> immutable SST -> compaction. Writes fast; reads may check levels; compaction cost."),
        mini_table([
            ["NoSQL category", "Data model / access"],
            ["Key-value", "Get/Put/Delete by key; value opaque"],
            ["Wide-column", "row-key + column family + timestamp; sparse rows"],
            ["Document", "JSON-like document; nested fields/arrays; indexes"],
            ["Graph", "nodes/edges/properties; traversal-heavy"],
            ["Relational", "fixed tuples; SQL joins; ACID constraints"],
        ], [0.9, 2.2], PALE_PURPLE, 4.0, 4.35),
        mini_table([
            ["Dynamo detail", "Why it matters"],
            ["consistent hashing", "incremental scale and placement"],
            ["virtual nodes", "load balance and failure redistribution"],
            ["N replicas", "availability/durability"],
            ["R+W>N", "quorum overlap for fresher reads"],
            ["vector clocks", "detect causality/conflicting versions"],
            ["semantic reconciliation", "app resolves conflicts"],
        ], [0.95, 2.2], PALE_PURPLE, 4.0, 4.35),
        P("<b>MongoDB FPTP optimiser:</b> runs candidate plans step-wise; first with enough progress wins. Different from stats-only cost-based optimisation; empirical but extra work/possible bias."),
        P("<b>NoSQL answer must include:</b> category, data model, query/access path, consistency/CAP, partition/replication, and one suitable use case."),
        section("FINAL TEMPLATES", RED),
        P("<b>Index answer:</b> use [index] on [attrs] because workload has [predicate/order/join]. It saves [scan/sort/random I/O] by [mechanism]. Trade-off [space/update]. Alternative bad because [range/equality/selectivity]."),
        P("<b>Platform answer:</b> use [system] because workload needs [ACID/indexed SQL | distributed batch | low-latency stream | flexible docs]. Mechanism [optimizer/shuffle/pub-sub/document]. Trade-off [shuffle/startup/consistency/schema]."),
        P("<b>Distributed design:</b> partition by [key] because filters/joins use [key], enabling pruning/local joins. Replicate only read-heavy/stable data; updates make replicas expensive."),
        P("<b>RA answer:</b> outer π for SELECT; σ for filters; ρ duplicate attrs; convert σ join condition over × into ⋈; push σ/π down; explain fewer tuples/intermediates."),
        P("<b>Do not overclaim:</b> indexes/platforms are workload-dependent. Always mention selectivity, data size, sortedness, memory, network movement, and update/consistency cost."),
    ]

    doc.build(story)


if __name__ == "__main__":
    build_doc()
    print(OUT)
