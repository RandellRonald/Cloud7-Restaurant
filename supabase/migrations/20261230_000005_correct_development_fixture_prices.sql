-- Safe, metadata-gated correction. ₹680 is 68000 paise; 680 is ₹6.80.
update public.menu_dishes set price_paise = price_paise * 100
where is_development_sample = true and price_paise between 1 and 9999 and slug like 'dev-%';
