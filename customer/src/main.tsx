import { StrictMode, useEffect, useMemo, useRef, useState } from 'react'
import { createRoot } from 'react-dom/client'
import '../../shared/design-tokens.css'
import './styles.css'
import { supabase } from './lib/supabase'

type Dish = { name: string; description: string; price: number; category: string; image?: string; soldOut?: boolean }
const fallbackDishes: Dish[] = [
  { name: 'Burrata Pugliese', description: 'Tomato petals, basil oil, sea salt', price: 680, category: 'Starters' },
  { name: 'Wild Mushroom Arancini', description: 'Fontina, black pepper, sage', price: 540, category: 'Starters' },
  { name: 'Charred Octopus', description: 'Saffron potato, preserved lemon, parsley', price: 820, category: 'Starters' },
  { name: 'Tagliolini al Tartufo', description: 'Hand-cut pasta, winter truffle, parmigiano', price: 1450, category: 'Pasta & Risotto' },
  { name: 'Risotto alla Milanese', description: 'Carnaroli rice, saffron, aged parmesan', price: 980, category: 'Pasta & Risotto' },
  { name: 'Branzino al Sale', description: 'Roasted sea bass, fennel, lemon beurre blanc', price: 1680, category: 'From the Kitchen' },
  { name: 'Herb-Crusted Lamb', description: 'Rosemary jus, white beans, garden herbs', price: 1850, category: 'From the Kitchen' },
  { name: 'Panna Cotta', description: 'Vanilla bean, blood orange, pistachio', price: 520, category: 'Dolci' },
  { name: 'Tiramisu Classico', description: 'Mascarpone, espresso, cocoa', price: 480, category: 'Dolci' },
]
const fallbackCategories = ['Starters', 'Pasta & Risotto', 'From the Kitchen', 'Dolci']
const formatPrice = (paise: number) => `₹${(paise / 100).toLocaleString('en-IN')}`

function App() {
  const [entered, setEntered] = useState(false)
  const [dishes, setDishes] = useState<Dish[]>([])
  const [categories, setCategories] = useState<string[]>([])
  const [dataState, setDataState] = useState<'loading' | 'ready' | 'error'>('loading')
  const [page, setPage] = useState(0)
  const [direction, setDirection] = useState<'next' | 'prev'>('next')
  const [theme, setTheme] = useState(localStorage.getItem('cloud7-theme') || 'midnight')
  const [motion, setMotion] = useState(false)
  const [showPlate, setShowPlate] = useState(false)
  const [orderingMode, setOrderingMode] = useState(false)
  const [plate, setPlate] = useState<Record<string, number>>({})
  const [tableNumber, setTableNumber] = useState(localStorage.getItem('cloud7-table-number') || '')
  const [tableError, setTableError] = useState('')
  const [dragProgress, setDragProgress] = useState(0)
  const dragRef = useRef({ active: false, startX: 0, progress: 0 })
  const totalPages = categories.length + 1
  useEffect(() => { document.documentElement.dataset.theme = theme; localStorage.setItem('cloud7-theme', theme) }, [theme])
  // @ts-ignore Supabase nested relation inference is runtime-compatible with the selected shape.
  useEffect(() => { let active = true; const load = async () => { if (!supabase) { setDataState('error'); return } const [{ data: categoryRows, error: categoryError }, { data: dishRows, error: dishError }, { data: settings }] = await Promise.all([supabase.from('menu_categories').select('name,sort_order').eq('is_published', true).order('sort_order'), supabase.from('menu_dishes').select('name,description,price_paise,is_available,category:menu_categories(name)').eq('is_published', true).order('sort_order'), supabase.from('restaurant_settings').select('theme_key').eq('published', true).maybeSingle()]); if (!active) return; if (categoryError || dishError || !categoryRows?.length || !dishRows?.length) { setDataState('error'); return } setCategories(categoryRows.map(row => row.name)); setDishes(dishRows.map(row => ({ name: row.name, description: row.description, price: row.price_paise, category: (row.category as { name: string } | null)?.name || '', soldOut: !row.is_available }))); if (settings?.theme_key) setTheme(settings.theme_key); setDataState('ready') }; void load(); return () => { active = false } }, [])
  const activeCategory = categories[Math.max(0, page - 1)]
  const pageDishes = useMemo(() => dishes.filter(d => d.category === activeCategory), [activeCategory])
  const items = Object.entries(plate).map(([name, quantity]) => ({ dish: dishes.find(d => d.name === name)!, quantity })).filter(x => x.dish)
  const plateTotal = items.reduce((sum, item) => sum + item.dish.price * item.quantity, 0)
  const move = (next: number) => { setDirection(next > page ? 'next' : 'prev'); setPage(Math.max(0, Math.min(totalPages - 1, next))) }
  const add = (name: string) => { const dish = dishes.find(item => item.name === name); if (!dish || dish.soldOut) return; setPlate(current => ({ ...current, [name]: (current[name] || 0) + 1 })) }
  const change = (name: string, delta: number) => setPlate(current => { const next = (current[name] || 0) + delta; const copy = { ...current }; if (next <= 0) delete copy[name]; else copy[name] = next; return copy })
  const validateTable = () => { const valid = /^\d{1,3}$/.test(tableNumber.trim()); setTableError(valid ? '' : 'Enter a valid table number.'); if (valid) localStorage.setItem('cloud7-table-number', tableNumber.trim()); return valid }
  const canPlaceOrder = items.length > 0 && /^\d{1,3}$/.test(tableNumber.trim())
  const platePanel = showPlate ? <div className="plate-backdrop final-plate" onClick={() => setShowPlate(false)}><aside className="plate-drawer" data-no-turn onClick={e => e.stopPropagation()}><button className="close-button" onClick={() => setShowPlate(false)}>Close ×</button><p className="page-eyebrow">Your selection</p><h2>My Plate</h2>{items.length === 0 ? <div className="empty-plate"><span>✦</span><p>Your plate is waiting.<br />Add a dish from the menu.</p></div> : <>{items.map(({dish, quantity}) => <div className="plate-item" key={dish.name}><div><strong>{dish.name}</strong><small>{formatPrice(dish.price)} each</small><small>Subtotal · {formatPrice(dish.price * quantity)}</small></div><div className="quantity"><button onClick={() => change(dish.name, -1)}>−</button><span>{quantity}</span><button onClick={() => change(dish.name, 1)}>+</button></div></div>)}<div className="plate-total"><span>Estimated total</span><strong>{formatPrice(plateTotal)}</strong></div><label className="table-field">Table number<input value={tableNumber} onChange={e => { setTableNumber(e.target.value); setTableError('') }} inputMode="numeric" placeholder="Enter table number" aria-invalid={Boolean(tableError)} /></label>{tableError && <p className="table-error">{tableError}</p>}<div className="plate-actions"><button className="order-button" disabled={!canPlaceOrder} onClick={validateTable}>Place order</button><button className="view-menu-button drawer-view" onClick={() => { setOrderingMode(false); setShowPlate(false) }}>Continue browsing</button></div><p className="order-note">Orders require verified table access and a connected ordering service. No order has been submitted.</p></>}</aside></div> : null
  const emptyOrderControls = showPlate && items.length === 0 ? <div className="empty-order-controls" data-no-turn><label className="table-field">Table number<input value={tableNumber} onChange={e => { setTableNumber(e.target.value); setTableError('') }} inputMode="numeric" placeholder="Enter table number" /></label><button className="order-button" disabled>Place order</button><button className="view-menu-button drawer-view" onClick={() => { setOrderingMode(false); setShowPlate(false) }}>Continue browsing</button></div> : null
  const beginDrag = (event: React.PointerEvent<HTMLDivElement>) => { if (page === 0 || motion || event.button > 0 || (event.target as HTMLElement).closest('button,a,[data-no-turn]')) return; dragRef.current = { active: true, startX: event.clientX, progress: 0 }; event.currentTarget.setPointerCapture(event.pointerId); setDragProgress(0) }
  const updateDrag = (event: React.PointerEvent<HTMLDivElement>) => { if (!dragRef.current.active) return; const progress = Math.max(-1, Math.min(1, (dragRef.current.startX - event.clientX) / Math.max(event.currentTarget.clientWidth, 1))); dragRef.current.progress = progress; setDragProgress(progress) }
  const endDrag = (event: React.PointerEvent<HTMLDivElement>) => { if (!dragRef.current.active) return; const progress = dragRef.current.progress; dragRef.current.active = false; setDragProgress(0); if (event.currentTarget.hasPointerCapture(event.pointerId)) event.currentTarget.releasePointerCapture(event.pointerId); if (progress > .22 && page < totalPages - 1) move(page + 1); else if (progress < -.22 && page > 0) move(page - 1) }
  return <main className={`${motion ? 'reduced-motion ' : ''}${orderingMode ? 'ordering-mode' : 'browse-mode'}`}><style>{`.browse-mode .add-dish { display: none; } .book-page.page-dragging { animation: none !important; transition: none !important; cursor: grabbing; }`}</style>{platePanel}{emptyOrderControls}
    {dataState === 'error' ? <section className="cover-stage"><div className="menu-cover"><span className="cover-kicker">MENU UNAVAILABLE</span><span className="cover-title">Cloud<span>7</span></span><span className="cover-subtitle">We could not load the current menu. Please try again shortly.</span></div></section> : !entered ? <section className="cover-stage" aria-label="Cloud7 menu cover">
      <div className="ambient-orb" /><div className="cover-shadow" />
      <button className="menu-cover" onClick={() => setEntered(true)} aria-label="Open Cloud7 menu">
        <span className="cover-rule" /><span className="cover-kicker">EST. 2024 · KITCHEN & WINE</span><span className="cover-title">Cloud<span>7</span></span><span className="cover-subtitle">A modern continental table</span><span className="cover-emblem">✦</span><span className="cover-rule" />
      </button>
      <p className="open-prompt">Tap to open the menu <span>↗</span></p>
    </section> : <section className="menu-shell">
      <header className="topbar"><button className="brand-mark" onClick={() => setEntered(false)} aria-label="Return to cover">C<span>7</span></button><div className="location"><span className="status-dot" />Table menu <strong>—</strong> General access</div><div className="top-actions"><button className="quiet-control" onClick={() => setMotion(v => !v)} aria-pressed={motion}>{motion ? 'Motion off' : 'Motion on'}</button>{orderingMode && <button className="view-menu-button" onClick={() => { setOrderingMode(false); setShowPlate(false) }}>View menu</button>}<button className="plate-button" onClick={() => { setOrderingMode(true); setShowPlate(true) }}>My Plate <b>{items.reduce((n, x) => n + x.quantity, 0)}</b></button></div></header>
      <div className={`book-wrap ${dragRef.current.active ? 'is-dragging' : ''}`}><div className={`book-page ${direction} ${page === 0 ? 'index-page' : ''} ${dragRef.current.active ? 'page-dragging' : ''}`} key={page} onPointerDown={beginDrag} onPointerMove={updateDrag} onPointerUp={endDrag} onPointerCancel={endDrag} style={{ '--drag-progress': dragProgress } as React.CSSProperties}>
        {page === 0 ? <><div className="page-eyebrow">Cloud7 · The menu</div><h1>Gather<br /><em>beautifully.</em></h1><p className="intro-copy">A considered menu for long lunches, late dinners and the people who make both worth remembering.</p><div className="index-heading"><span>Contents</span><i /></div><nav className="category-index" aria-label="Menu categories">{categories.map((category, i) => <button key={category} onClick={() => move(i + 1)}><span>{String(i + 1).padStart(2, '0')}</span><strong>{category}</strong><small>Explore the kitchen <b>↗</b></small></button>)}</nav><div className="page-footer"><span>Cloud7 Restaurant</span><span>01</span></div></> : <><div className="page-head"><span>{String(page).padStart(2, '0')} / {String(totalPages - 1).padStart(2, '0')}</span><span>{activeCategory}</span></div><div className="editorial-head"><p>From our table</p><h2>{activeCategory}</h2><div className="head-line" /></div><div className={`dish-grid ${pageDishes.some(d => d.image) ? 'has-images' : ''}`}>{pageDishes.map((dish, i) => <article className={`dish ${dish.soldOut ? 'sold-out' : ''}`} key={dish.name}>{dish.image && <img src={dish.image} alt="" loading="lazy" />}{!dish.image && <span className="dish-number">0{i + 1}</span>}<div className="dish-copy"><div className="dish-line"><h3>{dish.name}</h3><span>{formatPrice(dish.price)}</span></div><p>{dish.description}</p>{dish.soldOut ? <small className="availability">Currently unavailable</small> : <button className="add-dish" onClick={() => add(dish.name)}>Add to plate <span>+</span></button>}</div></article>)}</div><div className="page-footer"><span>Cloud7 · {activeCategory}</span><span>{String(page + 1).padStart(2, '0')}</span></div></>}
      </div></div>
      <div className="book-controls"><button onClick={() => move(page - 1)} disabled={page === 0} aria-label="Previous page">← <span>Previous</span></button><div className="page-dots">{Array.from({length: totalPages}).map((_, i) => <button key={i} className={i === page ? 'active' : ''} onClick={() => move(i)} aria-label={`Go to page ${i + 1}`} />)}</div><button onClick={() => move(page + 1)} disabled={page === totalPages - 1} aria-label="Next page"><span>Next</span> →</button></div>
    </section>}
    {showPlate && <div className="plate-backdrop" onClick={() => setShowPlate(false)}><aside className="plate-drawer" data-no-turn onClick={e => e.stopPropagation()}><button className="close-button" onClick={() => setShowPlate(false)}>Close ×</button><p className="page-eyebrow">Your selection</p><h2>My Plate</h2>{items.length === 0 ? <div className="empty-plate"><span>✦</span><p>Your plate is waiting.<br />Add a dish from the menu.</p></div> : <>{items.map(({dish, quantity}) => <div className="plate-item" key={dish.name}><div><strong>{dish.name}</strong><small>{formatPrice(dish.price)} each</small></div><div className="quantity"><button onClick={() => change(dish.name, -1)}>−</button><span>{quantity}</span><button onClick={() => change(dish.name, 1)}>+</button></div></div>)}<div className="plate-total"><span>Estimated total</span><strong>{formatPrice(plateTotal)}</strong></div><p className="order-note">Table ordering will be available when this menu is connected to a table QR.</p><button className="view-menu-button drawer-view" onClick={() => { setOrderingMode(false); setShowPlate(false) }}>View menu</button></>}</aside></div>}
  </main>
}
createRoot(document.getElementById('root')!).render(<StrictMode><App /></StrictMode>)
