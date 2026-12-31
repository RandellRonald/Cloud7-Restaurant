export const formatInr=(paise:number)=>`₹${(paise/100).toLocaleString('en-IN')}`
export const inrToPaise=(rupees:number)=>Math.round(rupees*100)
export const reorder=(items:Array<{id:string}>,from:number,to:number)=>{const next=[...items];const [item]=next.splice(from,1);next.splice(to,0,item);return next}
export const canAddDish=(soldOut:boolean)=>!soldOut
export const plateTotal=(items:Array<{price:number;quantity:number}>)=>items.reduce((sum,item)=>sum+item.price*item.quantity,0)
