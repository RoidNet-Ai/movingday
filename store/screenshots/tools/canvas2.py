# -*- coding: utf-8 -*-
"""Canvas layouts per store: Apple 6.7in 1290x2796, Google Play 1080x1920 (9:16)."""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from framelib import fonts_css, icon, MOTIFS, darken

PROFILES = {
    # Every number of the frame lives here: change a canvas by changing these,
    # never by editing the CSS strings below.
    "apple": dict(W=1290, H=2796, brand_top=104, brand_size=34, dot=64, icon=34, inset=96,
                  head_top=250, steps=(104, 92, 84, 76), sub=44, sub_small=40, sub_w=1000,
                  sub_gap=84, head_gap=110, phone_inset=66, phone_w=1158,
                  phone_scale=2.9242, dot_radius=20, screen_min=700, floor=1700, radius=66, cap_lo=660, cap_hi=1120),
    # THE FIT, because three numbers here have to agree and two of them did not.
    # A Play capture is 1080x1920, drawn at 396 CSS px wide, so it is 704 CSS px
    # tall; at scale s the card is 704*s px. The canvas is 1920 and the phone
    # starts at phone_top 540, so the card has 1920 - 540 = 1380 px before it
    # runs off the bottom edge, and 40 px of that is the paper the frame wants
    # under the phone. 1340 / 704 = 1.903, so s = 754/396 and the card is 1341 px,
    # ending at 1881 with 39 px of paper below it.
    # At the old 984 px width the card was 1749 px and the canvas cut the bottom
    # 370 - the app's own nav bar and its labels, sliced through the glyphs on
    # every Play frame. At 790 the card was 1404 px and still reached the edge
    # (540 + 1404 = 1944), so its last 24 rows were cut. Neither is a crop the
    # frame can show: the whole screen has to fit inside the canvas.
    "play": dict(W=1080, H=1920, brand_top=74, brand_size=26, dot=48, icon=26, inset=70,
                 head_top=170, steps=(84, 74, 68, 62), sub=33, sub_small=29, sub_w=817,
                 # 746, not 754: the English Play listing is shot at 1080x2032,
                 # and a whole 2032-row screen needs 1404 px of card where this
                 # canvas has 1405 at its tallest caption. 754 put the card 14 px
                 # over, which the render refuses rather than clips. The eight
                 # pixels come off the card's width, not off the screen: every
                 # frame still shows its capture whole or cut on a paper row.
                 sub_gap=56, head_gap=77, phone_inset=48, phone_w=746,
                 phone_scale=746/396.0, dot_radius=14, screen_min=440, floor=980, radius=46, cap_lo=540, cap_hi=800),
    # The iPad frame: 2064x2752, the 13-inch portrait size App Store Connect
    # asks for. A tablet capture is 2064x2752, so at 396 CSS px wide it is 528
    # CSS px tall; at scale s the card is 528*s. The canvas is 2752 and the card
    # may start no lower than 632 if 40 px of paper are to stay under it, so
    # 2752 - 632 - 40 = 2080 is the tallest card, and 2080 / 528 = 3.939, which
    # is 1560 / 396. That leaves 252 px either side: a tablet frame with the
    # app's own column in the middle of it.
    "ipad": dict(W=2064, H=2752, brand_top=120, brand_size=44, dot=84, icon=44, inset=200,
                 head_top=250, steps=(96, 88, 80, 72), sub=52, sub_small=46, sub_w=1400,
                 sub_gap=90, head_gap=120, phone_inset=252, phone_w=1560,
                 phone_scale=1560/396.0, dot_radius=26, screen_min=900, floor=2000, radius=80, cap_lo=560, cap_hi=632),
}


def canvas_html(p, lang, app_name, headline, sub, phone_inner, motif="list",
                phone_top="auto", phone_scale=None, headline_size=None, profile="apple",
                phone_h=None, sub_lines=None, geometry=None):
    pr = PROFILES[profile]
    W, H = pr["W"], pr["H"]
    if phone_scale is None:
        phone_scale = pr["phone_scale"]
    rtl = lang == "ar"
    fam = "'Almarai', sans-serif" if rtl else "'Noto Sans', 'Almarai', sans-serif"
    hlen = len(headline) * (0.95 if rtl else 1.0)
    hlen = max(hlen, 12)
    steps = pr["steps"]
    if headline_size is not None:
        size = headline_size
    elif hlen > 56:
        size = steps[3]
    elif hlen > 44:
        size = steps[2]
    elif hlen > 34:
        size = steps[1]
    else:
        size = steps[0]
    sub_size = pr["sub"] if len(sub or "") < 78 else pr["sub_small"]
    # A caption may carry its own line break: the count here keeps the card where
    # the words need it, and the <br> in the markup is what draws it.
    nlines = headline.count("\n") + 1
    # The line box the CSS draws is exactly size*1.09. Multiplying a rounded
    # per-line height by the count drifts from the block the browser draws by up
    # to a pixel a line, so the product stays whole and is rounded once, where it
    # places something.
    lh = size * 1.09
    sub_top = int(pr["head_top"] + lh * nlines + pr["inset"] * 0.42)
    text_w = pr["sub_w"]
    sub_html = ""
    if sub:
        # How many lines the browser wraps a caption into is a measurement of the
        # drawn block, not a number this file can work out: the face is resolved by
        # the browser and the wrap is greedy at the drawn width. An average
        # character width (0.52em) guessed it wrong in both languages, so the count
        # comes in from whoever measured the render instead of being estimated here.
        if sub_lines is None:
            raise ValueError(
                "canvas_html: a caption needs sub_lines, the number of lines the "
                "browser draws it in at sub_w and sub_size. Measure it from a render "
                "and pass it; do not estimate it from len(sub).")
        sub_html = (f"<div class='sub' style='top:{sub_top}px;font-size:{sub_size}px;"
                    f"max-width:{text_w}px;color:rgba(255,255,255,.88)'>{sub}</div>")
        auto_top = sub_top + int(sub_lines * sub_size * 1.36) + pr["sub_gap"]
    else:
        auto_top = int(pr["head_top"] + lh * nlines + pr["head_gap"])
    if phone_top == "auto":
        phone_top = min(pr["cap_hi"], max(pr["cap_lo"], auto_top))
    cap = H - phone_top + int(30 * W / 1290)
    # Card height: the build fills this in from a measurement pass. Left as the
    # frame-bottom cap here so the HTML renders sensibly on its own.
    # A requested height is the height of the crop the card holds, so it is used
    # as given. The floor and the cap are what this canvas has room for, and
    # neither may override the crop: the floor left 22 px of blank paper under
    # movingday's Apple cards, and the cap clipped the bottom fifth off every Play
    # frame in the fleet - real pixels of a screen nobody could see all of. A card
    # that does not fit is a composition error, so it is refused here and the
    # profile's phone width is what has to change.
    if phone_h is None:
        phone_h = cap
    else:
        phone_h = int(phone_h)
        if phone_h > cap:
            raise SystemExit(
                "card height: the crop needs %d px, this canvas has %d at this "
                "caption - narrow the profile's phone_w to %d px"
                % (phone_h, cap, int(pr["phone_w"] * cap / phone_h)))
    # The geometry is reported, not recomputed elsewhere: a caller that writes
    # it down beside the frame gets the numbers this function laid the card out
    # with, so the sidecar and the picture cannot disagree.
    if geometry is not None:
        geometry.update({
            "canvas_w": int(W), "canvas_h": int(H),
            "phone_top": int(phone_top), "phone_h": int(phone_h),
            "cap": int(cap), "profile": profile,
        })
    k = W / 1290.0
    return f"""<!doctype html><html lang="{lang}" dir="{'rtl' if rtl else 'ltr'}"><head>
<meta charset="utf-8"><style>{fonts_css(rtl)}
*{{box-sizing:border-box;margin:0;padding:0}}
body{{width:{W}px;height:{H}px;overflow:hidden;background:#000}}
.canvas{{position:relative;width:{W}px;height:{H}px;overflow:hidden;
  background:linear-gradient(163deg, {p.primary} 0%, {p.deep} 62%, {darken(p.deep,0.25)} 100%);
  font-family:{fam};color:#fff}}
.glow{{position:absolute;border-radius:50%;
  background:radial-gradient(circle, rgba(255,255,255,.18) 0%, rgba(255,255,255,0) 70%)}}
.brand{{position:absolute;top:{pr['brand_top']}px;inset-inline-start:{pr['inset']}px;
  inset-inline-end:{pr['inset']}px;display:flex;align-items:center;gap:{int(24*k)}px;
  font-size:{pr['brand_size']}px;font-weight:700;letter-spacing:.06em;text-transform:uppercase}}
.brand .dot{{width:{pr['dot']}px;height:{pr['dot']}px;border-radius:{pr['dot_radius']}px;
  display:flex;align-items:center;justify-content:center;flex:0 0 auto}}
.headline{{position:absolute;top:{pr['head_top']}px;inset-inline-start:{pr['inset']}px;
  inset-inline-end:{pr['inset']}px;font-weight:800;line-height:1.09;letter-spacing:-0.01em}}
.sub{{position:absolute;inset-inline-start:{pr['inset']}px;inset-inline-end:{pr['inset']}px;
  font-weight:400;line-height:1.36}}
.phone{{position:absolute;inset-inline-start:{pr['phone_inset']}px;width:{pr['phone_w']}px;
  top:{phone_top}px;height:{phone_h}px;border-radius:{pr['radius']}px;overflow:hidden;background:{p.paper};
  box-shadow:0 50px 130px rgba(0,0,0,.34)}}
.scaler{{position:absolute;top:0;left:0;width:396px;transform-origin:top left;transform:scale({phone_scale})}}
.screen{{width:396px;min-height:{pr['screen_min']}px;position:relative}}
</style></head><body data-card-scale="{phone_scale}" data-card-floor="{pr['floor']}" data-card-cap="{cap}"><div class="canvas">
<div class="glow" style="width:{int(1200*k)}px;height:{int(1200*k)}px;top:-{int(520*k)}px;inset-inline-end:-{int(380*k)}px"></div>
<div class="glow" style="width:{int(900*k)}px;height:{int(900*k)}px;top:{int(120*k)}px;inset-inline-start:-{int(420*k)}px;opacity:.55"></div>
<div class="brand" style="color:rgba(255,255,255,.94)">
  <span class="dot" style="background:rgba(255,255,255,.16)">{icon(MOTIFS.get(motif,'list'),pr['icon'],'#fff')}</span>
  <span>{app_name}</span>
</div>
<div class="headline" style="font-size:{size}px">{headline.replace(chr(10), '<br>')}</div>
{sub_html}
<div class="phone"><div class="scaler">
<div class="screen" style="background:{p.paper}">{phone_inner}</div>
</div></div>
</div>

</body></html>"""
