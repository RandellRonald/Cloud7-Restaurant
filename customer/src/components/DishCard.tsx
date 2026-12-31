import type { ReactNode } from 'react'

export type MenuVariant = { id: string; display_name: string; price_paise: number; is_available: boolean }
export type MenuDish = { id?: string; name: string; description: string; price: number; image?: string; soldOut?: boolean; variants?: MenuVariant[] }

const price = (paise: number) => `₹${(paise / 100).toLocaleString('en-IN')}`

export function DishCard({ dish, index, onAdd }: { dish: MenuDish; index: number; onAdd: (variantId?: string) => void }): ReactNode {
  const variants = (dish.variants || []).filter(variant => variant.is_available)
  return <article className={`dish ${dish.soldOut ? 'sold-out' : ''}`}>
    {dish.image ? <img src={dish.image} alt="" loading="lazy" /> : <span className="dish-number">0{index + 1}</span>}
    <div className="dish-copy">
      <div className="dish-line"><h3>{dish.name}</h3><span>{variants.length ? 'Select portion' : price(dish.price)}</span></div>
      <p>{dish.description}</p>
      {dish.soldOut ? <small className="availability">Currently unavailable</small> : variants.length ? <div className="variant-options" aria-label={`Choose a portion of ${dish.name}`}>
        {variants.map(variant => <button className="add-dish variant-choice" key={variant.id} onClick={() => onAdd(variant.id)}>{variant.display_name}<span>{price(variant.price_paise)}</span></button>)}
      </div> : <button className="add-dish" onClick={() => onAdd()}>Add to plate <span>+</span></button>}
    </div>
  </article>
}
