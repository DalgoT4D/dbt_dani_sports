CREATE TABLE state_district_lookup (
    state TEXT,
    district TEXT
);

INSERT INTO state_district_lookup (state, district) VALUES
-- Bihar
('Bihar', 'Gaya'),
('Bihar', 'Muzaffarpur'), 
('Bihar', 'Aurangabad'),
('Bihar', 'Begusarai'),
('Bihar', 'Nawada'),

-- Jharkhand  
('Jharkhand', 'Hazaribagh'),
('Jharkhand', 'Ranchi'),
('Jharkhand', 'Khunti'),
('Jharkhand', 'Simdega'),
('Jharkhand', 'Dumka'),
('Jharkhand', 'Giridih'),
('Jharkhand', 'Palamu'),
('Jharkhand', 'West Singhbhum'),

-- Madhya Pradesh
('Madhya Pradesh', 'Chhatarpur'),
('Madhya Pradesh', 'Guna'),
('Madhya Pradesh', 'Khandwa'),
('Madhya Pradesh', 'Singrauli'),
('Madhya Pradesh', 'Vidisha'),

-- Uttar Pradesh
('Uttar Pradesh', 'Chandauli'),
('Uttar Pradesh', 'Chitrakoot'),
('Uttar Pradesh', 'Fatehpur'),
('Uttar Pradesh', 'Siddharth Nagar'),  -- Corrected spelling
('Uttar Pradesh', 'Sonbhadra');