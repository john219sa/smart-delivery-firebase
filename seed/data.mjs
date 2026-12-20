export const categoriesData = [
  { nameAr: 'برجر', nameEn: 'Burgers' },
  { nameAr: 'بيتزا', nameEn: 'Pizza' },
  { nameAr: 'دجاج', nameEn: 'Chicken' },
  { nameAr: 'أكل مصري', nameEn: 'Egyptian' },
  { nameAr: 'حلويات', nameEn: 'Desserts' },
  { nameAr: 'أكل صحي', nameEn: 'Healthy' },
];

export const restaurantsData = [
  {
    name: 'Al Hara Kitchen',
    category: 'Egyptian',
    description: 'Home-style Egyptian dishes, cooked fresh every day.',
    rating: 4.7,
    fee: 12,
    lat: 31.2001,
    lng: 29.9187,
    sections: [
      {
        name: 'Main Dishes',
        items: [
          { name: 'Mahshi Combo', price: 120, description: 'Stuffed vine leaves, zucchini and peppers.', extras: [{ name: 'Extra rice', price: 15 }] },
          { name: 'Koshary Large', price: 55, description: 'Rice, lentils, pasta and crispy onions.', extras: [{ name: 'Extra sauce', price: 5 }, { name: 'Extra onions', price: 8 }] },
        ],
      },
      {
        name: 'Sides',
        items: [
          { name: 'Baladi Salad', price: 30, description: 'Fresh tomato, cucumber and parsley.', extras: [] },
          { name: 'Tahini Dip', price: 25, description: 'Creamy sesame dip.', extras: [] },
        ],
      },
    ],
  },
  {
    name: 'Crispy Chicken Co.',
    category: 'Chicken',
    description: 'Golden crispy chicken with signature sauces.',
    rating: 4.5,
    fee: 18,
    lat: 31.2065,
    lng: 29.9242,
    sections: [
      {
        name: 'Meals',
        items: [
          { name: 'Crispy 4 Pieces Meal', price: 140, description: 'Four crispy pieces with fries and coleslaw.', extras: [{ name: 'Extra garlic sauce', price: 10 }, { name: 'Spicy coating', price: 8 }] },
          { name: 'Chicken Strips Box', price: 95, description: 'Tender strips with dipping sauce.', extras: [{ name: 'Cheese dip', price: 12 }] },
        ],
      },
      {
        name: 'Drinks',
        items: [
          { name: 'Soft Drink', price: 20, description: 'Chilled can.', extras: [] },
          { name: 'Fresh Lemonade', price: 35, description: 'Mint lemonade.', extras: [] },
        ],
      },
    ],
  },
  {
    name: 'Burger House',
    category: 'Burgers',
    description: 'Juicy handmade burgers, grilled to order.',
    rating: 4.6,
    fee: 15,
    lat: 31.1952,
    lng: 29.9101,
    sections: [
      {
        name: 'Burgers',
        items: [
          { name: 'Classic Burger', price: 95, description: 'Beef patty, cheddar, lettuce and house sauce.', extras: [{ name: 'Extra cheese', price: 10 }, { name: 'Bacon', price: 20 }] },
          { name: 'Double Smash', price: 135, description: 'Two smashed patties with caramelized onions.', extras: [{ name: 'Extra cheese', price: 10 }] },
        ],
      },
      {
        name: 'Sides',
        items: [
          { name: 'Fries', price: 35, description: 'Crispy salted fries.', extras: [{ name: 'Cheese sauce', price: 12 }] },
          { name: 'Onion Rings', price: 40, description: 'Beer-battered onion rings.', extras: [] },
        ],
      },
    ],
  },
  {
    name: 'Napoli Pizza',
    category: 'Pizza',
    description: 'Wood-fired pizza with a thin, crispy crust.',
    rating: 4.4,
    fee: 20,
    lat: 31.2108,
    lng: 29.9334,
    sections: [
      {
        name: 'Pizzas',
        items: [
          { name: 'Margherita', price: 110, description: 'Tomato sauce, mozzarella and basil.', extras: [{ name: 'Extra mozzarella', price: 20 }] },
          { name: 'Pepperoni', price: 145, description: 'Loaded with spicy pepperoni.', extras: [{ name: 'Extra mozzarella', price: 20 }, { name: 'Olives', price: 10 }] },
        ],
      },
      {
        name: 'Starters',
        items: [
          { name: 'Garlic Bread', price: 45, description: 'Warm bread with garlic butter.', extras: [] },
          { name: 'Caesar Salad', price: 65, description: 'Romaine, parmesan and croutons.', extras: [] },
        ],
      },
    ],
  },
  {
    name: 'Sweet Spot',
    category: 'Desserts',
    description: 'Cakes, waffles and ice cream made with love.',
    rating: 4.3,
    fee: 10,
    lat: 31.2033,
    lng: 29.9275,
    sections: [
      {
        name: 'Waffles and Crepes',
        items: [
          { name: 'Chocolate Waffle', price: 85, description: 'Belgian waffle with chocolate sauce.', extras: [{ name: 'Ice cream scoop', price: 20 }, { name: 'Nuts', price: 10 }] },
          { name: 'Strawberry Crepe', price: 75, description: 'Fresh strawberries and cream.', extras: [{ name: 'Nutella', price: 15 }] },
        ],
      },
      {
        name: 'Cakes',
        items: [
          { name: 'Red Velvet Slice', price: 70, description: 'Soft red velvet with cream cheese frosting.', extras: [] },
          { name: 'Molten Lava Cake', price: 80, description: 'Warm chocolate cake with a liquid center.', extras: [] },
        ],
      },
    ],
  },
  {
    name: 'Green Bowl',
    category: 'Healthy',
    description: 'Fresh bowls, wraps and smoothies.',
    rating: 4.2,
    fee: 14,
    lat: 31.1987,
    lng: 29.9150,
    sections: [
      {
        name: 'Bowls',
        items: [
          { name: 'Grilled Chicken Bowl', price: 105, description: 'Quinoa, grilled chicken and fresh vegetables.', extras: [{ name: 'Avocado', price: 25 }] },
          { name: 'Falafel Bowl', price: 80, description: 'Crispy falafel, hummus and greens.', extras: [{ name: 'Extra hummus', price: 12 }] },
        ],
      },
      {
        name: 'Smoothies',
        items: [
          { name: 'Mango Smoothie', price: 50, description: 'Fresh mango blended with yogurt.', extras: [] },
          { name: 'Green Detox', price: 55, description: 'Spinach, apple and ginger.', extras: [] },
        ],
      },
    ],
  },
];


