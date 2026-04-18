import json

with open('test/fixtures/the_ur_dragon.json') as f:
    d = json.load(f)

print('Top keys:', list(d.keys()))
print('Header:', d.get('header'))
cont = d.get('container', {})
print('Container keys:', list(cont.keys()))
jd = cont.get('json_dict', {})
print('json_dict keys:', list(jd.keys()))
card = jd.get('card', {})
print('Card keys:', sorted(card.keys()))
print('Card name:', card.get('name'))
print('Card sanitized:', card.get('sanitized'))
print('Card num_decks:', card.get('num_decks'))
print('Card potential_decks:', card.get('potential_decks'))
cls = jd.get('cardlists', [])
print('Cardlists:', len(cls))
for cl in cls:
    tag = cl.get('tag')
    cv = cl.get('cardviews', [])
    print('  tag=%s header=%s views=%d' % (tag, cl.get('header'), len(cv)))
    if cv:
        first = cv[0]
        print('    first keys:', sorted(first.keys()))
        print('    first name:', first.get('name'), 'num_decks:', first.get('num_decks'), 'synergy:', first.get('synergy'))
    if len(cls) > 5:
        break

p = d.get('panels', {})
print('Panel keys:', list(p.keys()))
pc = p.get('piechart', {})
pcc = pc.get('content', [])
print('Piechart content:', len(pcc))
if pcc:
    print('  First:', pcc[0])
cc = p.get('combocounts', [])
print('Combos:', len(cc))
if cc:
    print('  First:', cc[0])
lk = p.get('links', [])
print('Link sections:', len(lk))
for s in lk:
    print('  %s: %d items' % (s.get('header'), len(s.get('items', []))))
    for it in s.get('items', [])[:2]:
        print('    ', it)

# Check all panel types
for k in sorted(p.keys()):
    v = p[k]
    if isinstance(v, list):
        print('Panel[%s]: list len=%d' % (k, len(v)))
        if v and k not in ('combocounts', 'links', 'articles'):
            print('  sample:', v[0])
    elif isinstance(v, dict):
        print('Panel[%s]: dict keys=%s' % (k, list(v.keys())))

# Check top-level keys that differ from card page
sim = d.get('similar', [])
print('Similar:', len(sim))
print('Description:', d.get('description', '')[:200] if d.get('description') else None)
