USE korporatechikka;
ALTER TABLE products ADD COLUMN colour_family VARCHAR(50) NULL;
UPDATE products SET colour_family='midi-skirt', name='The Midi Skirt' WHERE id IN (5,15,16);
