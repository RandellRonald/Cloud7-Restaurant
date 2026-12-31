export const formatInr=(paise:number)=>`₹${(paise/100).toLocaleString('en-IN')}`
export const inrToPaise=(rupees:number)=>Math.round(rupees*100)
export const reorder=(items:Array<{id:string}>,from:number,to:number)=>{const next=[...items];const [item]=next.splice(from,1);next.splice(to,0,item);return next}
export const canAddDish=(soldOut:boolean)=>!soldOut
export type VariantOption={id:string;display_name:string;price_paise:number;is_available:boolean}
export const availableVariants=(variants:VariantOption[])=>variants.filter(variant=>variant.is_available)
export const variantPrice=(variant:VariantOption|undefined,basePrice:number)=>variant?.is_available?variant.price_paise:basePrice
export const plateTotal=(items:Array<{price:number;quantity:number}>)=>items.reduce((sum,item)=>sum+item.price*item.quantity,0)
