-- BoiShelf Database Seed Data
-- This file populates the database with sample data for testing

-- Insert sample user profiles
INSERT INTO public.user_profiles (user_id, name, email, phone, gender, birth, location, is_seller)
VALUES
  ('550e8400-e29b-41d4-a716-446655440001'::uuid, 'John Doe', 'john@example.com', '555-0001', 'Male', '1990-01-15', 'New York', true),
  ('550e8400-e29b-41d4-a716-446655440002'::uuid, 'Jane Smith', 'jane@example.com', '555-0002', 'Female', '1992-05-20', 'Los Angeles', true),
  ('550e8400-e29b-41d4-a716-446655440003'::uuid, 'Bob Johnson', 'bob@example.com', '555-0003', 'Male', '1988-08-30', 'Chicago', false),
  ('550e8400-e29b-41d4-a716-446655440004'::uuid, 'Alice Williams', 'alice@example.com', '555-0004', 'Female', '1995-03-10', 'Houston', true),
  ('550e8400-e29b-41d4-a716-446655440005'::uuid, 'Charlie Brown', 'charlie@example.com', '555-0005', 'Male', '1991-11-25', 'Phoenix', false)
ON CONFLICT (email) DO NOTHING;

-- Insert sample seller profiles
INSERT INTO public.seller_profiles (user_id, shop_name, shop_description, verification_status)
VALUES
  ('550e8400-e29b-41d4-a716-446655440001'::uuid, 'John\'s Book Store', 'Premium used books from a certified seller', 'verified'),
  ('550e8400-e29b-41d4-a716-446655440002'::uuid, 'Jane\'s Library', 'Rare and vintage books collection', 'verified'),
  ('550e8400-e29b-41d4-a716-446655440004'::uuid, 'Alice\'s Bookshelf', 'Educational and technical books', 'verified')
ON CONFLICT (user_id) DO NOTHING;

-- Insert sample books
INSERT INTO public.books (seller_id, book_name, description, price, category, condition, location, isbn, author, publication_year, language, pages, image_urls)
VALUES
  ('550e8400-e29b-41d4-a716-446655440001'::uuid, 'The Great Gatsby', 'A classic American novel about wealth and love', 15.99, 'Fiction', 'Like New', 'New York', '978-0743273565', 'F. Scott Fitzgerald', 1925, 'English', 180, ARRAY['https://example.com/gatsby.jpg']),
  ('550e8400-e29b-41d4-a716-446655440001'::uuid, 'To Kill a Mockingbird', 'A gripping tale of racial injustice and childhood', 14.99, 'Fiction', 'Good', 'New York', '978-0061120084', 'Harper Lee', 1960, 'English', 324, ARRAY['https://example.com/mockingbird.jpg']),
  ('550e8400-e29b-41d4-a716-446655440002'::uuid, '1984', 'A dystopian novel about totalitarianism', 16.99, 'Fiction', 'Excellent', 'Los Angeles', '978-0451524935', 'George Orwell', 1949, 'English', 328, ARRAY['https://example.com/1984.jpg']),
  ('550e8400-e29b-41d4-a716-446655440002'::uuid, 'The Catcher in the Rye', 'Coming of age story in New York', 13.99, 'Fiction', 'Good', 'Los Angeles', '978-0316769174', 'J.D. Salinger', 1951, 'English', 277, ARRAY['https://example.com/catcher.jpg']),
  ('550e8400-e29b-41d4-a716-446655440004'::uuid, 'Clean Code', 'A guide to writing better software', 34.99, 'Programming', 'Like New', 'Houston', '978-0132350884', 'Robert C. Martin', 2008, 'English', 464, ARRAY['https://example.com/cleancode.jpg']),
  ('550e8400-e29b-41d4-a716-446655440004'::uuid, 'Design Patterns', 'Reusable solutions to common problems', 54.99, 'Programming', 'Good', 'Houston', '978-0201633610', 'Gang of Four', 1994, 'English', 416, ARRAY['https://example.com/designpatterns.jpg'])
ON CONFLICT DO NOTHING;

-- Insert sample reviews
INSERT INTO public.reviews (user_id, book_id, rating, title, comment)
SELECT 
  '550e8400-e29b-41d4-a716-446655440003'::uuid,
  id,
  5,
  'Excellent book!',
  'Great condition and fast shipping'
FROM public.books
WHERE book_name = 'The Great Gatsby'
LIMIT 1
ON CONFLICT (user_id, book_id) DO NOTHING;

-- Insert sample seller reviews
INSERT INTO public.seller_reviews (reviewer_id, seller_id, rating, comment)
VALUES
  ('550e8400-e29b-41d4-a716-446655440003'::uuid, '550e8400-e29b-41d4-a716-446655440001'::uuid, 5, 'Excellent seller! Books arrived in perfect condition.'),
  ('550e8400-e29b-41d4-a716-446655440005'::uuid, '550e8400-e29b-41d4-a716-446655440002'::uuid, 5, 'Very responsive and professional. Highly recommended!')
ON CONFLICT DO NOTHING;

-- Insert sample favorites
INSERT INTO public.favorites (user_id, book_id)
SELECT 
  '550e8400-e29b-41d4-a716-446655440003'::uuid,
  id
FROM public.books
WHERE category = 'Fiction'
LIMIT 2
ON CONFLICT (user_id, book_id) DO NOTHING;

-- Insert sample search history
INSERT INTO public.search_history (user_id, query)
VALUES
  ('550e8400-e29b-41d4-a716-446655440003'::uuid, 'fiction books'),
  ('550e8400-e29b-41d4-a716-446655440005'::uuid, 'programming'),
  ('550e8400-e29b-41d4-a716-446655440003'::uuid, 'classic novels')
ON CONFLICT DO NOTHING;

-- Print success message
SELECT 'Sample data inserted successfully' as message;
