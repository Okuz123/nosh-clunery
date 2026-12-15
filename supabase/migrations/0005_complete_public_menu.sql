insert into public.menu_categories(name,sort_order) values
('Non Veg Tandoor',15),('Veg Noodles',16),('Non Veg Noodles',17),('Veg Soups',18),('Non Veg Soups',19),('Veg Curry',20),('Non Veg Curry',21),('Veg',22),('Non Veg',23),('Drinks (Beverages)',24)
on conflict(name) do nothing;

update public.menu_items m set category_id=c.id, name=case when m.name='Butter Chicken' then 'Butter Chicken Popular' else m.name end
from public.menu_categories c where c.name='Non Veg Curry' and m.name in ('Butter Chicken','Boneless Butter Chicken');

insert into public.menu_items(category_id,name,description,price,image_url,sort_order)
select c.id,v.name,v.description,v.price,v.image_url,v.sort_order
from (values
('Non Veg Tandoor','Chicken Tikka (8 Pieces)','Boneless chicken marinated with yogurt and spices, then grilled.',485::numeric,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',1),
('Non Veg Tandoor','Chicken Hariyali Tikka (8 Pieces)','Chicken tikka with mint, coriander and aromatic spices.',510,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',2),
('Non Veg Tandoor','Chicken Malai Tikka (8 Pieces)','Mild creamy chicken tikka with yogurt, cream and spices.',510,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',3),
('Non Veg Tandoor','Lemon Chicken Tikka','Boneless chicken tikka with lemon, yogurt and spices.',460,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',4),
('Non Veg Tandoor','Nosh Special Chicken Tikka (8 Pieces)','NOSH special chicken tikka.',565,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',5),
('Non Veg Tandoor','Chicken Seekh Kebab','Minced chicken kebab with herbs and spices.',345,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',6),
('Non Veg Tandoor','Tandoori Lemon Chicken','Tandoori chicken with a bright lemon marinade.',460,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',7),
('Non Veg Tandoor','Tandoori Chicken','Yogurt and spice-marinated chicken cooked in a tandoor.',460,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',8),
('Non Veg Tandoor','Afghani Chicken','Creamy yogurt-marinated chicken with gentle spices.',550,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',9),
('Non Veg Tandoor','Nosh Tandoori Tikka Platter','A mixed platter of chicken and paneer tikka varieties.',1150,'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',10),
('Veg Noodles','Hakka Noodles','Stir-fried noodles with vegetables and sauces.',360,'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=900&q=80',1),
('Veg Noodles','Garlic Noodles','Noodles tossed with garlic and savoury sauce.',385,'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=900&q=80',2),
('Veg Noodles','Schezwan Noodles','Vegetable noodles with spicy Schezwan sauce.',385,'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=900&q=80',3),
('Non Veg Noodles','Chicken Hakka Noodles','Stir-fried noodles with chicken and vegetables.',425,'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=900&q=80',1),
('Non Veg Noodles','Chicken Garlic Noodles','Chicken noodles with a savoury garlic sauce.',450,'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=900&q=80',2),
('Non Veg Noodles','Chicken Schezwan Noodles','Chicken and vegetable noodles in spicy Schezwan sauce.',450,'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=900&q=80',3),
('Veg Soups','Hot N Sour Soup','Tangy and spicy vegetable soup with fresh vegetables.',205,'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',1),
('Veg Soups','Sweet Corn Soup','Sweet corn and mixed vegetable soup.',195,'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',2),
('Veg Soups','Manchow Soup','Spicy vegetable soup with crispy noodle garnish.',220,'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',3),
('Veg Soups','Lemon Coriander Soup','Light soup with lemon and fresh coriander.',190,'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',4),
('Non Veg Soups','Hot N Sour Chicken Soup','Tangy and spicy soup with shredded chicken.',240,'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',1),
('Non Veg Soups','Sweet Corn Soup with Chicken','Creamy sweet corn soup with chicken.',230,'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',2),
('Non Veg Soups','Manchow Soup with Shredded Chicken','Spicy soup with shredded chicken and vegetables.',250,'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',3),
('Non Veg Soups','Lemon Chicken Coriander Soup','Chicken soup with lemon and fresh coriander.',230,'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',4),
('Veg Curry','Mix Veg','Mixed vegetables in a rich spiced gravy.',450,'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?auto=format&fit=crop&w=900&q=80',1),
('Veg Curry','Mushroom Masala','Mushrooms in a spiced onion and tomato gravy.',335,'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?auto=format&fit=crop&w=900&q=80',2),
('Non Veg Curry','Chicken Kanti','Chicken sautéed with onions, tomatoes and spices.',510,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',1),
('Non Veg Curry','Chicken Masala','Chicken cooked in a thick spiced gravy.',570,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',2),
('Non Veg Curry','Chicken Handi','Chicken in a rich aromatic curry.',570,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',3),
('Non Veg Curry','Boneless Chicken Shahi Kurma','Boneless chicken in a creamy mildly spiced sauce.',610,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',4),
('Non Veg Curry','Chicken Tikka Masala','Roasted chicken tikka in a creamy tomato masala.',630,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',5),
('Non Veg Curry','Kadhai Chicken','Chicken cooked with onion, tomato and fresh ground spices.',570,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',6),
('Non Veg Curry','Chicken Rara','Chicken and minced chicken in a spiced gravy.',570,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',7),
('Veg','Steamed Rice','Steamed long-grain rice.',210,'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=900&q=80',1),
('Veg','Jeera Rice','Basmati rice tempered with cumin and whole spices.',270,'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=900&q=80',2),
('Veg','Veg Fried Rice','Fried rice with mixed vegetables.',300,'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=900&q=80',3),
('Veg','Veg Schezwan Fried Rice','Vegetable fried rice with spicy Schezwan sauce.',310,'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=900&q=80',4),
('Veg','Veg Biryani','Basmati rice cooked with vegetables and aromatic spices.',420,'https://images.unsplash.com/photo-1563379091339-03246963d96c?auto=format&fit=crop&w=900&q=80',5),
('Veg','Veg Mexican Rice','Rice with vegetables and Mexican-inspired seasoning.',420,'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=900&q=80',6),
('Non Veg','Chicken Fried Rice','Fried rice with chicken, vegetables and garlic.',410,'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=900&q=80',1),
('Non Veg','Non Veg Schezwan Fried Rice','Spicy Schezwan fried rice with chicken.',435,'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=900&q=80',2),
('Non Veg','Chicken Biryani','Basmati rice layered with chicken and aromatic spices.',470,'https://images.unsplash.com/photo-1563379091339-03246963d96c?auto=format&fit=crop&w=900&q=80',3),
('Non Veg','Boneless Chicken Biryani','Boneless chicken biryani with aromatic spices.',495,'https://images.unsplash.com/photo-1563379091339-03246963d96c?auto=format&fit=crop&w=900&q=80',4),
('Non Veg','Mexican Rice with Chicken','Chicken and rice with tomatoes and spices.',485,'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=900&q=80',5),
('Non Veg','Chicken Tikka Biryani','Chicken tikka layered with aromatic basmati rice.',495,'https://images.unsplash.com/photo-1563379091339-03246963d96c?auto=format&fit=crop&w=900&q=80',6),
('Non Veg','Chicken Pulao','Basmati rice cooked with chicken, spices and herbs.',510,'https://images.unsplash.com/photo-1563379091339-03246963d96c?auto=format&fit=crop&w=900&q=80',7),
('Drinks (Beverages)','Coca-Cola (250 ml)','Coca-Cola 250 ml PET bottle.',19,'https://images.unsplash.com/photo-1554866585-cd94860890b7?auto=format&fit=crop&w=900&q=80',1),
('Drinks (Beverages)','Pepsi Cola (400 ml)','Pepsi Cola 400 ml PET bottle.',19,'https://images.unsplash.com/photo-1554866585-cd94860890b7?auto=format&fit=crop&w=900&q=80',2)
) as v(category,name,description,price,image_url,sort_order)
join public.menu_categories c on c.name=v.category
where not exists(select 1 from public.menu_items m where m.name=v.name and m.category_id=c.id);
