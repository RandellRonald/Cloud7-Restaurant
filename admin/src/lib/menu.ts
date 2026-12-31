import { supabase } from './supabase'
export type Category={id:string;name:string;slug:string;sort_order:number;is_published:boolean}
export type Dish={id:string;category_id:string;name:string;description:string;price_paise:number;image_path:string|null;sort_order:number;is_available:boolean;is_published:boolean}
export type FoodTemplate={id:string;template_code:string;name:string;suggested_category:string;description:string|null;suggested_portions:unknown[];representative_image_path:string|null}
const db=()=>{if(!supabase)throw new Error('Supabase configuration is unavailable');return supabase}
export const restaurantId=async()=>{const {data,error}=await db().from('restaurants').select('id').eq('slug','cloud7-restaurant-dev').single();if(error)throw error;return data.id as string}
export const listCategories=async()=>{const {data,error}=await db().from('menu_categories').select('id,name,slug,sort_order,is_published').order('sort_order');if(error)throw error;return data as Category[]}
export const listDishes=async()=>{const {data,error}=await db().from('menu_dishes').select('id,category_id,name,description,price_paise,image_path,sort_order,is_available,is_published').order('sort_order');if(error)throw error;return data as Dish[]}
export const listFoodTemplates=async()=>{const {data,error}=await db().from('food_templates').select('id,template_code,name,suggested_category,description,suggested_portions,representative_image_path').eq('is_active',true).order('suggested_category,name');if(error)throw error;return data as FoodTemplate[]}
const slug=(s:string)=>s.toLowerCase().trim().replace(/[^a-z0-9]+/g,'-').replace(/^-|-$/g,'')
export const createCategory=async(r:string,name:string,order:number)=>{const {data,error}=await db().from('menu_categories').insert({restaurant_id:r,name:name.trim(),slug:slug(name),sort_order:order}).select().single();if(error)throw error;return data}
export const updateCategory=async(id:string,patch:Partial<Category>)=>{const {data,error}=await db().from('menu_categories').update(patch).eq('id',id).select().single();if(error)throw error;return data}
export const reorderCategories=async(categories:Category[],from:number,to:number)=>{
  if(to<0||to>=categories.length||from===to)return categories
  const next=[...categories],item=next.splice(from,1)[0]
  next.splice(to,0,item)
  try {
    // Update sequentially so a failed row is attributable and the UI never
    // reports a misleading generic error after a concurrent partial update.
    for (const [index, category] of next.entries()) {
      await updateCategory(category.id,{sort_order:index})
    }
    return next
  } catch(error) {
    const detail = error instanceof Error ? error.message : String(error)
    throw new Error(`Category order was not saved: ${detail || 'database update failed'}`)
  }
}
export const removeCategory=async(id:string)=>{const {count,error}=await db().from('menu_dishes').select('id',{count:'exact',head:true}).eq('category_id',id);if(error)throw error;if(count)throw new Error('Move or delete the dishes in this category first.');const result=await db().from('menu_categories').delete().eq('id',id);if(result.error)throw result.error}
export const createDish=async(r:string,input:Omit<Dish,'id'>)=>{const {data,error}=await db().from('menu_dishes').insert({...input,restaurant_id:r,slug:`${slug(input.name)}-${Date.now()}`}).select().single();if(error)throw error;return data}
export const updateDish=async(id:string,patch:Partial<Dish>)=>{const {data,error}=await db().from('menu_dishes').update(patch).eq('id',id).select().single();if(error)throw error;return data}
export const removeDish=async(id:string,path?:string|null)=>{const {error}=await db().from('menu_dishes').delete().eq('id',id);if(error)throw error;if(path)await db().storage.from('dish-images').remove([path])}
export const removeDishImage=async(id:string,path:string)=>{const store=db().storage.from('dish-images');const {data:refs,error:refError}=await db().from('menu_dishes').select('id').eq('image_path',path);if(refError)throw refError;if((refs||[]).some(row=>row.id!==id))throw new Error('This image is still referenced by another dish.');const {error}=await db().from('menu_dishes').update({image_path:null}).eq('id',id);if(error)throw error;const removed=await store.remove([path]);if(removed.error){await db().from('menu_dishes').update({image_path:path}).eq('id',id);throw removed.error}}
export const listDevelopmentSamples=async()=>{const [categories,dishes]=await Promise.all([db().from('menu_categories').select('id,name,slug,is_development_sample').eq('is_development_sample',true),db().from('menu_dishes').select('id,name,image_path,is_development_sample').eq('is_development_sample',true)]);if(categories.error)throw categories.error;if(dishes.error)throw dishes.error;return {categories:categories.data||[],dishes:dishes.data||[]}}
export const removeDevelopmentSamples=async()=>{const samples=await listDevelopmentSamples();for(const dish of samples.dishes){if(dish.image_path)await db().storage.from('dish-images').remove([dish.image_path]);const result=await db().from('menu_dishes').delete().eq('id',dish.id).eq('is_development_sample',true);if(result.error)throw result.error}for(const category of samples.categories){const result=await db().from('menu_categories').delete().eq('id',category.id).eq('is_development_sample',true);if(result.error)throw result.error}return samples}
export const publicImageUrl=(path:string|null)=>path?db().storage.from('dish-images').getPublicUrl(path).data.publicUrl:null
export const uploadDishImage=async(r:string,d:string,file:File,old?:string|null)=>{if(!['image/jpeg','image/png','image/webp'].includes(file.type))throw new Error('Only JPG, PNG and WebP images are supported');if(file.size>5*1024*1024)throw new Error('Images must be 5 MB or smaller');const b=await createImageBitmap(file),scale=Math.min(1,1600/Math.max(b.width,b.height)),c=document.createElement('canvas');c.width=Math.round(b.width*scale);c.height=Math.round(b.height*scale);c.getContext('2d')!.drawImage(b,0,0,c.width,c.height);const blob=await new Promise<Blob>((ok,no)=>c.toBlob(x=>x?ok(x):no(new Error('Compression failed')),'image/webp',.82));const path=`${r}/${d}-${Date.now()}.webp`,store=db().storage.from('dish-images');const up=await store.upload(path,blob,{contentType:'image/webp'});if(up.error)throw up.error;const {error}=await db().from('menu_dishes').update({image_path:path}).eq('id',d);if(error){await store.remove([path]);throw error}if(old&&old!==path)await store.remove([old]);return path}
