insert into public.menu_categories(name,sort_order) values
('Veg Starters',10),('Non Veg Starters',11),('Indian Main Course',12),('OG Shakes',13),('Signature Shakes',14)
on conflict(name) do nothing;
insert into public.menu_items(category_id,name,description,price,image_url,sort_order)
select c.id,v.name,v.description,v.price,v.image_url,v.sort_order
from (values
('Veg Starters','French Fries','Golden fries with a crisp finish.',205::numeric,'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?auto=format&fit=crop&w=900&q=80',1),
('Veg Starters','Honey Chilli Potato','Crispy potato tossed in a sweet chilli glaze.',295,'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?auto=format&fit=crop&w=900&q=80',2),
('Veg Starters','Chilli Mushroom','Crispy mushrooms with an Indo-Chinese sauce.',410,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',3),
('Veg Starters','Veg Manchurian','Vegetable bites in a savoury Indo-Chinese sauce.',360,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',4),
('Non Veg Starters','Jeera Chicken','Chicken with toasted cumin and warming spices.',425,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',5),
('Non Veg Starters','Chicken Hot & Crispy','Crispy seasoned chicken.',485,'https://images.unsplash.com/photo-1562967914-608f82629710?auto=format&fit=crop&w=900&q=80',6),
('Non Veg Starters','Garlic Chicken','Chicken with a rich garlic-forward flavour.',475,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',7),
('Non Veg Starters','Fiery Chicken','Chicken tossed in a hot and spicy sauce.',510,'https://images.unsplash.com/photo-1562967914-608f82629710?auto=format&fit=crop&w=900&q=80',8),
('Non Veg Starters','Crispy Fried Chicken','Crunchy fried chicken with a spiced coating.',510,'https://images.unsplash.com/photo-1562967914-608f82629710?auto=format&fit=crop&w=900&q=80',9),
('Indian Main Course','Butter Chicken','Creamy tomato-based chicken curry.',610,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',10),
('Indian Main Course','Boneless Butter Chicken','Boneless chicken in a creamy butter sauce.',660,'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?auto=format&fit=crop&w=900&q=80',11),
('OG Shakes','Mango Shake','Chilled mango and milk shake.',230,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',12),
('OG Shakes','Chocolate Shake','Rich chocolate milkshake.',230,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',13),
('OG Shakes','Vanilla Shake','Classic creamy vanilla shake.',230,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',14),
('OG Shakes','Strawberry Shake','Strawberry milkshake.',230,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',15),
('OG Shakes','Banana Shake','Creamy banana shake.',230,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',16),
('Signature Shakes','Nutella Crunch Shake','Chocolate-hazelnut shake with crunchy pieces.',245,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',17),
('Signature Shakes','Lotus Biscoff Shake','Biscoff cookie and spread milkshake.',260,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',18),
('Signature Shakes','Classic Oreo Shake','Vanilla shake blended with Oreo cookies.',245,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',19),
('Signature Shakes','Dark Chocolate Overloaded','Dark chocolate shake.',245,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',20),
('Signature Shakes','Dry Fruit Shake','Milkshake with mixed dry fruits.',245,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',21),
('Signature Shakes','Dates & Almond Shake','Dates and almonds blended with milk.',245,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',22),
('Signature Shakes','Gems Shake','Chocolate-candy shake.',245,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',23),
('Signature Shakes','Badam Shake','Almond shake with aromatic spices.',245,'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=900&q=80',24)
) as v(category,name,description,price,image_url,sort_order)
join public.menu_categories c on c.name=v.category
where not exists(select 1 from public.menu_items m where m.name=v.name and m.category_id=c.id);