import { describe, expect, it } from 'vitest'
import { canAddDish, formatInr, inrToPaise, plateTotal, reorder } from './domain'
describe('Cloud7 menu invariants',()=>{
 it('formats integer paise as INR',()=>expect(formatInr(123450)).toBe('₹1,234.5'))
 it('converts INR to integer paise',()=>expect(inrToPaise(680)).toBe(68000))
 it('calculates plate totals in paise',()=>expect(plateTotal([{price:68000,quantity:2},{price:45000,quantity:1}])).toBe(181000))
 it('blocks sold-out dishes',()=>expect(canAddDish(true)).toBe(false))
 it('reorders categories without changing membership',()=>expect(reorder([{id:'a'},{id:'b'},{id:'c'}],2,0).map(x=>x.id)).toEqual(['c','a','b']))
})
