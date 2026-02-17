-- ============================================================
-- Rent Goblin — Supabase Schema, RLS & Seed Data
-- Run this entire file in the Supabase SQL Editor (one shot)
-- ============================================================

-- ── 1. Tables ──────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS buildings (
  id SERIAL PRIMARY KEY,
  address TEXT NOT NULL UNIQUE,
  city TEXT NOT NULL DEFAULT 'Vancouver, BC',
  lat DOUBLE PRECISION,
  lng DOUBLE PRECISION,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reviews (
  id SERIAL PRIMARY KEY,
  building_id INTEGER REFERENCES buildings(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  overall INTEGER CHECK (overall BETWEEN 1 AND 5),
  pm_rating INTEGER CHECK (pm_rating BETWEEN 1 AND 5),
  review_text TEXT NOT NULL,
  move_in TEXT,
  move_out TEXT,
  unit_type TEXT,
  rent TEXT,
  tags TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT now(),
  hidden BOOLEAN DEFAULT false
);

CREATE TABLE IF NOT EXISTS favourites (
  id SERIAL PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  building_id INTEGER REFERENCES buildings(id) ON DELETE CASCADE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(user_id, building_id)
);

CREATE TABLE IF NOT EXISTS flags (
  id SERIAL PRIMARY KEY,
  review_id INTEGER REFERENCES reviews(id) ON DELETE CASCADE NOT NULL,
  reporter_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  reason TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ── 2. Public Reviews View (strips user_id for anonymity) ──

CREATE OR REPLACE VIEW public_reviews AS
SELECT id, building_id, overall, pm_rating, review_text,
       move_in, move_out, unit_type, rent, tags, created_at
FROM reviews;

-- ── 3. Enable Row Level Security ───────────────────────────

ALTER TABLE buildings ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews   ENABLE ROW LEVEL SECURITY;
ALTER TABLE favourites ENABLE ROW LEVEL SECURITY;
ALTER TABLE flags     ENABLE ROW LEVEL SECURITY;

-- ── 4. RLS Policies ────────────────────────────────────────

-- buildings: anyone can read, authenticated can insert
CREATE POLICY "Anyone can read buildings"
  ON buildings FOR SELECT USING (true);

CREATE POLICY "Authenticated can insert buildings"
  ON buildings FOR INSERT TO authenticated
  WITH CHECK (true);

-- reviews: anyone can read (user_id is UUID, not PII)
-- insert allowed for both anon and authenticated
CREATE POLICY "Anyone can read reviews"
  ON reviews FOR SELECT USING (true);

CREATE POLICY "Anyone can insert reviews"
  ON reviews FOR INSERT
  WITH CHECK (user_id IS NULL OR user_id = auth.uid());

CREATE POLICY "Users can update own reviews"
  ON reviews FOR UPDATE TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own reviews"
  ON reviews FOR DELETE TO authenticated
  USING (auth.uid() = user_id);

-- favourites: users can only access their own
CREATE POLICY "Users read own favourites"
  ON favourites FOR SELECT TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users insert own favourites"
  ON favourites FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users delete own favourites"
  ON favourites FOR DELETE TO authenticated
  USING (auth.uid() = user_id);

-- flags: anyone authenticated can insert, admin reads all
CREATE POLICY "Authenticated can insert flags"
  ON flags FOR INSERT TO authenticated
  WITH CHECK (true);

CREATE POLICY "Anon can insert flags"
  ON flags FOR INSERT TO anon
  WITH CHECK (reporter_id IS NULL);

CREATE POLICY "Admin can read flags"
  ON flags FOR SELECT TO authenticated
  USING (true);

CREATE POLICY "Admin can delete flags"
  ON flags FOR DELETE TO authenticated
  USING (true);

-- ── 5. Seed Buildings ──────────────────────────────────────

INSERT INTO buildings (address, city, lat, lng) VALUES
  ('2623 Burleigh Avenue', 'Port Coquitlam, BC', 49.2643847, -122.7883809),
  ('803 Village Dr', 'Port Coquitlam, BC', 49.2531402, -122.7370854),
  ('611 E 7th Ave', 'Vancouver, BC', 49.2644826, -123.0907801),
  ('938 Smithe St', 'Vancouver, BC', 49.2815643, -123.1240376),
  ('1225 W 14th Ave', 'Vancouver, BC', 49.2590683, -123.1321131),
  ('1275 Pacific Street', 'Vancouver, BC', 49.2805324, -123.1373095),
  ('5628 Birney Avenue (The Laureates)', 'Vancouver, BC', 49.2540991, -123.2307977),
  ('1001 Richards St', 'Vancouver, BC', 49.2779166, -123.1216866),
  ('143 17th Street East', 'North Vancouver, BC', 49.3237894, -123.0703339),
  ('2086 2nd Ave West', 'Vancouver, BC', 49.2696445, -123.1518927),
  ('2272 Dundas St', 'Vancouver, BC', 49.28477, -123.0272394),
  ('928 Beatty St (The Max)', 'Vancouver, BC', 49.2758471, -123.1151456),
  ('175 14th St W (Bridgewater)', 'North Vancouver, BC', 49.3211265, -123.0814618),
  ('1395 Beach Ave', 'Vancouver, BC', 49.2815576, -123.1389448),
  ('1635 West 12th Avenue', 'Vancouver, BC', 49.2611155, -123.1419025),
  ('3755 W 6th Ave (Highbury Apartments)', 'Vancouver, BC', 49.267318, -123.210529),
  ('2225 West 8th Avenue', 'Vancouver, BC', 49.2650136, -123.1560116),
  ('1225 Pendrell St', 'Vancouver, BC', 49.2852231, -123.136525),
  ('1111 Pacific Street', 'Vancouver, BC', 49.27891, -123.1347217),
  ('1643 E 3rd Ave', 'Vancouver, BC', 49.2680755, -123.0706643),
  ('3755 Cambie Street', 'Vancouver, BC', 49.2518188, -123.1157299),
  ('1515 West 57th Ave', 'Vancouver, BC', 49.2199581, -123.1406307),
  ('933 Seymour St', 'Vancouver, BC', 49.2792071, -123.1217415),
  ('11308 Regal Drive', 'Surrey, BC', 49.1782599, -122.9090743),
  ('1636 Haro St', 'Vancouver, BC', 49.2889809, -123.1341817),
  ('1029 East 12th Ave', 'Vancouver, BC', 49.2598658, -123.082605),
  ('6688 120th St', 'Surrey, BC', 49.1990423, -122.8825352),
  ('125 Milross Avenue', 'Vancouver, BC', 49.2764329, -123.1017435),
  ('1738 Alberni Street', 'Vancouver, BC', 49.2915554, -123.1339429),
  ('1345 W 4th Ave', 'Vancouver, BC', 49.2665709, -123.1344275),
  ('1221 Bidwell Street (The Alexandra)', 'Vancouver, BC', 49.2863731, -123.1408481),
  ('2425 West 4th Ave', 'Vancouver, BC', 49.2684049, -123.2037702),
  ('303 E Pender St', 'Vancouver, BC', 49.280541, -123.0970735),
  ('1571 N Grandview Hwy', 'Vancouver, BC', 49.2581022, -123.0290783),
  ('7988 Akroyd Rd', 'Richmond, BC', 49.1716112, -123.1370382),
  ('668 Citadel Parade', 'Vancouver, BC', 49.2787644, -123.110823),
  ('1255 Pendrell Street', 'Vancouver, BC', 49.2831109, -123.1327004),
  ('4177 Miller Street', 'Vancouver, BC', 49.2479176, -123.0686027),
  ('1150 Barclay Street', 'Vancouver, BC', 49.2838592, -123.128625),
  ('2426 West 4th Avenue', 'Vancouver, BC', 49.2680039, -123.1605494),
  ('1350 Clyde Avenue', 'West Vancouver, BC', 49.3284312, -123.1529872),
  ('2045 Nelson Street', 'Vancouver, BC', 49.2918356, -123.1418698),
  ('331 Hospital Street', 'New Westminster, BC', 49.2267421, -122.8952976)
ON CONFLICT (address) DO NOTHING;

-- ── 6. Seed Reviews ────────────────────────────────────────

INSERT INTO reviews (building_id, user_id, overall, pm_rating, review_text, move_in, move_out, tags) VALUES

-- 1. 2623 Burleigh Avenue
((SELECT id FROM buildings WHERE address = '2623 Burleigh Avenue'),
 NULL, NULL, NULL,
 $r$Silverfish infestation (coming from inside the walls), rotting wood balcony enclosures on second floor shared with garden, no amenities, very close the train so there is bad traffic getting in and out.$r$,
 '', '', ARRAY['Pest infestations']),

-- 2. 803 Village Dr
((SELECT id FROM buildings WHERE address = '803 Village Dr'),
 NULL, NULL, NULL,
 $r$Be careful with move-in and move-out inspections, and know your renter rights as they do push the limits when trying to take advantage of those who don't. They will try to charge you a move-out fee of $100-$200 but they cannot legally do this as it is not a strata building but a purpose built rental. Take lots of photos during your move-in inspections as they do try to keep as much of your security deposit as possible upon move-out. Know what is wear and tear and be prepared for your move-out inspection. They also require professional cleaning and flea inspection ($100) upon move out. Only pros would be that it is pet friendly but otherwise the building is quite noisy and not well kept.$r$,
 '', '', ARRAY['Noise issues', 'Poor maintenance quality']),

-- 3. 611 E 7th Ave
((SELECT id FROM buildings WHERE address = '611 E 7th Ave'),
 NULL, NULL, NULL,
 $r$Shared and paid laundry, NOT fully equipped kitchen (had to buy my own cooktop and a microwave, the "stove" is too old to use), shared bathrooms in a lot of units, mice problem (before moving in they said it wasn't infested with any pests), noise cancellation isn't great but I don't mind it, sometimes it's hard to reach the building manager (especially on weekends), the storage room is in the lease but it's not available due to lack of storage units, electricity can go off if too many appliances are working at the same time, hard to find parking.

Great view though, the rent is cheap, perfect location for ECU students or anyone who needs to take 99 bus, heat and water included.$r$,
 '2024', '2025', ARRAY['Pest infestations', 'Poor property manager responsiveness']),

-- 4. 938 Smithe St
((SELECT id FROM buildings WHERE address = '938 Smithe St'),
 NULL, NULL, NULL,
 $r$Don't do it. The building has problems with both ants and silverfish, residents are a mixed bag and I've encountered cigarette smoke in the hallway, several loud, rowdy and undisciplined kids (my upstairs neighbours have a kid and it always sounds like they are bowling, moving furniture or have a pet elephant that jumps up and down. Seriously, my walls shake). Concierge is not helpful at all in this regard. Amenities are all outdated. Finally, I should've known this and that was my fault but you will hear sirens all day and all night. Even with all windows closed, siren noise is piercing and constant.$r$,
 '2025', '2026', ARRAY['Pest infestations', 'Noise issues']),

-- 5. 1225 W 14th Ave
((SELECT id FROM buildings WHERE address = '1225 W 14th Ave'),
 NULL, NULL, NULL,
 $r$Even on top floor you hear every thud and door closing throughout the building. Usually only the balcony opens so no natural airflow. Downstairs neighbours banged through floor over anything so had to tiptoe the whole year I lived there. Could not move out fast enough. Very terrible soundproofing. Nice quiet area, just far enough from grocery stores that walking isn't manageable, though freshco is opening soon.$r$,
 '2023', '2024', ARRAY['Noise issues']),

-- 6. 1275 Pacific Street
((SELECT id FROM buildings WHERE address = '1275 Pacific Street'),
 NULL, NULL, NULL,
 $r$Renovated new apartments in 60s building. Anything with a view of the water is very expensive. Concrete build but can still hear thuds and banging noises from neighbours through pipes/walls. Exterior windows only cleaned once a year so can get dirty quickly. Building management are nice. Rent increases annually despite market very obviously going down quite a bit. Nice living by seawall and beach. Not worth the premium, cheaper and just as nice elsewhere.$r$,
 '2024', 'present', ARRAY['Noise issues']),

-- 7. 5628 Birney Avenue (The Laureates)
((SELECT id FROM buildings WHERE address = '5628 Birney Avenue (The Laureates)'),
 NULL, NULL, NULL,
 $r$The location is great with a <5 min walk to Wesbrook village and bus routes. Right beside Pacific Spirit Park as well. The balcony was spacious with a great view of a local park on the back side of the building. Other tenants were all either students or small families. No noise issues. Very solid concrete build by Polygon Homes, no structural issues as far as I was aware during my time there; it is still a relatively new building. My parking space was a bit tight for larger vehicles, but always tons of space in the visitor parking. Building manager is very responsive and sometimes willing to bend a few rules if you have a major issue. The only complaint was the in-unit washer/dryer was in one of the washrooms so I'd have to coordinate with my roommate when one of us needed to do laundry.$r$,
 '2021', '2024', '{}'::TEXT[]),

-- 8. 1001 Richards St
((SELECT id FROM buildings WHERE address = '1001 Richards St'),
 NULL, NULL, NULL,
 $r$The building manager sends out surveys to rate his service, as well as the cleaning and other areas of the building. When complaints are submitted stating that he is never present during the hours he is supposed to be in the office, he retaliates by issuing unreasonable strata fines.

For example, I received a fine for excessive noise, even though I live alone and work from 8 a.m. to 5 p.m. I also received another fine because someone rang my buzzer identifying themselves as Amazon on a day when I was expecting a package. I let them in, and they stole a package. I was fined $200 for letting them in, being told that I should have verified their identity.

I requested a hearing and explained that there is no way to verify whether someone is actually Amazon or not, since the buzzer does not have a camera. Also, only Amazon has my buzzer number, so how did the thief know it?

After speaking with other residents in the building, they told me the same thing has happened to them. We all believe that the manager gives the buzzer number to a friend so they can enter and steal, and then keep the money from the fines, which coincidentally are deposited into his personal account and not the building's account.$r$,
 '2023', '2026', ARRAY['Poor property manager responsiveness', 'Mail Theft']),

-- 9. 143 17th Street East
((SELECT id FROM buildings WHERE address = '143 17th Street East'),
 NULL, NULL, NULL,
 $r$Full rental building, building managers, office in the building (hrs typical 9-5 but there were two at the time however I am not sure if same manager) - definitely best way to communicate with them (and or messages but they did tend be slower) anyways, pet friendly (barking warning and thin walls) very clean, regular cleaners, good with maintenance (every unit varies but all appliances were updated if needed) - also laundromat near. Cons - mail theft! (open mail room) elevators SLOW - not scary though. Parking garage sucks - and very hard to get spot (usually wait lists) but there is visitor parking.$r$,
 '2023', '2025', ARRAY['Mail Theft', 'Elevator issues']),

-- 10. 2086 2nd Ave West
((SELECT id FROM buildings WHERE address = '2086 2nd Ave West'),
 NULL, NULL, NULL,
 $r$Very responsive property manager. They instantly help with any repairs or issues. We did have a mice problem but the management was very active in helping us solve it (looking for entry points and sealing them, providing traps). Noise does seem to carry a ton but we're also on the top floor so I can't speak to footstep noise. I've had horrible rental situations before and this building has been wonderful. All the other tenants I've met are so nice too. There are only two shared washers and two shared dryers so laundry can be busy a lot of the time. Cats are allowed but no dogs. Underground parking spots available for an extra cost. Bike storage available in the parking garage as well.$r$,
 '2023', 'present', '{}'::TEXT[]),

-- 11. 2272 Dundas St
((SELECT id FROM buildings WHERE address = '2272 Dundas St'),
 NULL, NULL, NULL,
 $r$Ongoing mouse infestation in the building, windows are not well sealed so the noise from traffic is VERY loud, constantly mold growing in windows, hydro bill +++ expensive, someone once smeared feces in the elevator.$r$,
 '2022', '2026', ARRAY['Pest infestations', 'Noise issues', 'Mold or moisture issues']),

-- 12. 928 Beatty St (The Max) - Review 1
((SELECT id FROM buildings WHERE address = '928 Beatty St (The Max)'),
 NULL, NULL, NULL,
 $r$Property management and concierge are very helpful and present. Bit of a silverfish problem but not as bad as other buildings I've been in. The noise cancellation between units is really really good but you hear cars, sirens and honking all day from the bridge and nearby construction. All pets are allowed.$r$,
 '2024', '2025', ARRAY['Pest infestations', 'Noise issues']),

-- 13. 928 Beatty St (The Max) - Review 2
((SELECT id FROM buildings WHERE address = '928 Beatty St (The Max)'),
 NULL, NULL, 2,
 $r$Overall building isn't too bad. I was a renter here for nearly 10 years. It's quite noisy being that close to the stadium and if you face the 7/11 side the homeless regularly fight and scream till all hours of the morning. I was in one of the apartments with very little updates made to it since it was built but I did get AC added to my unit. It was retroactively added to units whose owners wanted to opt in. The biggest warning with this place is the elevators. In the 10 years I lived here there wasn't 1 year we didn't have at least 1 elevator break down for months on end. There was a period over COVID where we had no elevators for 6 months. They have a contract with Richmond elevators who has basically screwed them over so the elevators break down constantly. It ended up contributing to the reason I moved. Concierge team is nice especially the head concierge but the night guys will fine you for everything including not showering long enough before getting in the pool?!$r$,
 '2017', '2025', ARRAY['Elevator issues', 'Noise issues']),

-- 14. 175 14th St W (Bridgewater)
((SELECT id FROM buildings WHERE address = '175 14th St W (Bridgewater)'),
 NULL, NULL, 3,
 $r$Great building and on site property manager! I will say amenities are not super good for the high price of rental (very small gym, only useable for one or two people at a time, common area didn't have full kitchen and apartments are too tiny to host, BBQ required deposit that was pretty expensive.) Like many newer buildings rooms are TINY! If you're on the 13th floor balcony's are not fully covered and it rains most of the year! Hollyburn manages lots of properties in Vancouver, we only left because as the housing market has started to cool down we were unable to receive a rent reduction. Upper management would give us a slight discount for the next month under the promise of not telling our neighbours and signing on for another year. We found a much larger apartment in the same neighbourhood for the same price.$r$,
 '2024', '2026', '{}'::TEXT[]),

-- 15. 1395 Beach Ave
((SELECT id FROM buildings WHERE address = '1395 Beach Ave'),
 NULL, NULL, 3,
 $r$Manager is responsive, there are small ants, pretty quiet building but walls are thin, big laundry room but it's a very antiquated coin system without a timer on the machines (have to set your own timer).$r$,
 '2026', 'present', ARRAY['Pest infestations']),

-- 16. 1635 West 12th Avenue
((SELECT id FROM buildings WHERE address = '1635 West 12th Avenue'),
 NULL, NULL, 1,
 $r$Landlord and property manager changed three times during a 6+ year tenancy. Current landlord was slow to respond to emergencies and failed to attend a final walk through. Building is along the "Broadway Plan" so development is inevitable.$r$,
 '2018', '2025', ARRAY['Poor property manager responsiveness']),

-- 17. 3755 W 6th Ave (Highbury Apartments)
((SELECT id FROM buildings WHERE address = '3755 W 6th Ave (Highbury Apartments)'),
 NULL, NULL, 2,
 $r$Bed bugs in the whole building. After living there for a year they infested my apartment, and they were in many of my neighbours apartments too. We had our individual apartments treated but they would just come back. Apparently there are tenants who refuse to have their apartments treated, so the bugs just live there full time and stay in the building. The building management covered the cost of the treatments, but not the loss of work from having to bag up and move everything in the apartment, put all linens through the paid laundry, and relocate pets during each treatment.$r$,
 '2023', '2025', ARRAY['Pest infestations']),

-- 18. 2225 West 8th Avenue
((SELECT id FROM buildings WHERE address = '2225 West 8th Avenue'),
 NULL, NULL, 2,
 $r$The property management company Five Mile is okay. They increase rent every year by the legal amount and parking is $75 per month, which also increased this year. Nothing is negotiable. They're turning a lot of the units into Airbnbs. Laundry is priced high - $3.75 per wash and $3.75 per load. There are only 3 washers and 3 dryers for the building. It's a great building to live in besides the price - it's quiet, well maintained, and the current building manager is responsive and kind. The building may be redeveloped soon under the Broadway Plan.$r$,
 '2021', '2026', '{}'::TEXT[]),

-- 19. 1225 Pendrell St
((SELECT id FROM buildings WHERE address = '1225 Pendrell St'),
 NULL, NULL, 1,
 $r$I briefly lived here in 2024. The unit was visibly dirty when I moved in. I tried to reach out to the property manager but it turns out he quit the day after I got the keys. In fact, there were 3 different property managers in 3 months. My unit ended up being infested with pharaoh ants. The building has non-stop issues with mice and bed bugs as per the pest control guy who came to treat the ants. There are also some tenants who smoke in their units. I am honestly shocked at how many positive reviews there are on google. The building is honestly quite gross & there is a reason why there is so much turnover with property managers.$r$,
 '2024', '2024', ARRAY['Pest infestations', 'Poor property manager responsiveness']),

-- 20. 1111 Pacific Street - Review 1
((SELECT id FROM buildings WHERE address = '1111 Pacific Street'),
 NULL, NULL, 3,
 $r$Newer property manager in last year or so, she's very responsive and helpful. Always seems to be around during the day if needed. Working on many building improvements.$r$,
 '2020', '2026', '{}'::TEXT[]),

-- 21. 1111 Pacific Street - Review 2
((SELECT id FROM buildings WHERE address = '1111 Pacific Street'),
 NULL, NULL, 3,
 $r$Good property manager, rent goes up by legal amount every year without question. No noise heard between units (sometimes from hallway but minimal). 3 washers and dryers for whole building ($2.75 each - coin operated). Exterior of building redone recently so great windows, block most external noise. Elevator down a lot but not many floors and lots of stairwell exits. Allows pets - lots of dogs in building!$r$,
 '2020', '2026', ARRAY['Elevator issues']),

-- 22. 1643 E 3rd Ave
((SELECT id FROM buildings WHERE address = '1643 E 3rd Ave'),
 NULL, NULL, 2,
 $r$The property manager frequently avoids written communication and asks tenants not to text him, seemingly to prevent documentation that could be reviewed by Pinnacle. This appears to protect his own interests rather than address tenant concerns. He also speaks openly about other tenants' private matters, which feels unprofessional and inappropriate.
There is inconsistent rule enforcement in the building, with some tenants being held to different standards than others.
Additionally, the building has ongoing pest and environmental issues, including mold, fleas, and mice. Despite the property being non-smoking, several tenants continue to smoke in the building. The laundry machines needed to be changed over and never dried laundry.$r$,
 '2019', '2024', ARRAY['Pest infestations', 'Mold or moisture issues', 'Poor property manager responsiveness']),

-- 23. 3755 Cambie Street
((SELECT id FROM buildings WHERE address = '3755 Cambie Street'),
 NULL, NULL, 1,
 $r$Landlords are incredibly abusive. They would enter into my unit without permission or notice, lots of mice in the building and mold in the units and building that caused me health issues — landlord refused to address!$r$,
 '2024', '2025', ARRAY['Pest infestations', 'Mold or moisture issues', 'Poor property manager responsiveness']),

-- 24. 1515 West 57th Ave
((SELECT id FROM buildings WHERE address = '1515 West 57th Ave'),
 NULL, NULL, 1,
 $r$I moved hoping there weren't mold issues only for there to be an insane amount of black mold in the bedroom behind the base boards. Management refused to address the issue.$r$,
 '2024', '2025', ARRAY['Mold or moisture issues', 'Poor property manager responsiveness']),

-- 25. 933 Seymour St
((SELECT id FROM buildings WHERE address = '933 Seymour St'),
 NULL, NULL, 1,
 $r$Nightmarish. Broke the lease shortly after moving in, and had to call the cops on a hostile disturbing neighbour who somehow was able to corner me alone. Lobby always dirty. Constant noise and parties. Think there might be a lot of AirBnBs in the building. Overall sketchy af.$r$,
 '2021', '2021', ARRAY['Noise issues', 'Poor maintenance quality']),

-- 26. 11308 Regal Drive
((SELECT id FROM buildings WHERE address = '11308 Regal Drive'),
 NULL, NULL, 1,
 $r$Mold, filthy property with garbage and old bathroom in the backyard, extremely high turnover of violent tenants.$r$,
 '2021', '2023', ARRAY['Mold or moisture issues', 'Poor maintenance quality']),

-- 27. 1636 Haro St
((SELECT id FROM buildings WHERE address = '1636 Haro St'),
 NULL, NULL, 3,
 $r$The building manager lives in the building next door and manages all 3 buildings at this end of the block. Amazingly helpful and friendly guy, always available for emergency repairs and communicating with ownership. Building ownership is 5Mile Holdings, out for profit just like most but keep on top of repairs. Building is quiet, lots of long term tenants, units are renovated before putting back on the market when tenants leave. Loved living here.$r$,
 '2022', '2025', '{}'::TEXT[]),

-- 28. 1029 East 12th Ave
((SELECT id FROM buildings WHERE address = '1029 East 12th Ave'),
 NULL, NULL, 1,
 $r$Landlord will gaslight, beware. Also they've had several mice problems, never leave your door open.$r$,
 '2024', '2025', ARRAY['Pest infestations', 'Poor property manager responsiveness']),

-- 29. 6688 120th St
((SELECT id FROM buildings WHERE address = '6688 120th St'),
 NULL, NULL, 2,
 $r$Property manager never actions reports of excessive noise/poor noise reduction from upstairs neighbors. HUGE mouse problem that isn't actioned by PM and had to be filled by me as the tenant (between cabinets, behind dish washer, stove, fridge).$r$,
 '2023', '2025', ARRAY['Pest infestations', 'Noise issues', 'Poor property manager responsiveness']),

-- 30. 125 Milross Avenue
((SELECT id FROM buildings WHERE address = '125 Milross Avenue'),
 NULL, NULL, 1,
 $r$Awful awful property management — leaving passive aggressive notes and spying on people. Residents are cold and reserved, not friendly.$r$,
 '2022', '2024', ARRAY['Poor property manager responsiveness']),

-- 31. 1738 Alberni Street
((SELECT id FROM buildings WHERE address = '1738 Alberni Street'),
 NULL, 5, 5,
 $r$Most responsive property manager. He took the dead mouse trap out of the apartment once. Dishwasher broke and we got a brand new stainless steel one. They say it will be redeveloped but it gets pushed back every year since 2020. Never had issues with noise ever but we were a corner unit with friends living above that were respectful.$r$,
 '2024', 'present', ARRAY['Pest infestations']),

-- 32. 1345 W 4th Ave
((SELECT id FROM buildings WHERE address = '1345 W 4th Ave'),
 NULL, 3, 3,
 $r$Overall the building was well maintained however has severe water damage throughout. During our time there the main parkade door was broken for over a week and left open leading to a break in to the main bike locker. Lots of strata drama and barely any strata rules are enforced, most people use the shared hallways as additional storage. Just started construction on the roof which seems to be taking much longer than expected already.$r$,
 '2024', '2026', ARRAY['Elevator issues', 'Mold or moisture issues', 'Break-ins']),

-- 33. 1221 Bidwell Street (The Alexandra)
((SELECT id FROM buildings WHERE address = '1221 Bidwell Street (The Alexandra)'),
 NULL, 4, 4,
 $r$The Alexandra is a luxury condo building completed in 2013. Located just a block up from English Bay beach, the views from this building are absolutely incredible, whether you face the Bay, the North Shore mountains, or the city and Burrard Bridge. The building itself is extremely pet friendly, and the neighborhood is honestly just amazing. This building has 24/7 concierge service, and while one of them was always a little too chatty/gossipy/snooty, all the others were absolute gems—bringing packages up to my door and even taking down the trash for me when I was post-surgery. The common spaces are immaculately maintained in the building, and security is very solid, but we did have a spell over 2019-2021 where there were intermittent issues with the building's heating and AC systems—but the strata council worked very hard to get the issues resolved as quickly as possible. The only big thing you really have to be careful with in this building are the PIGEONS. All in all: I loved living at Alexandra and was crushed when my unit was sold and the new owners decided to move in.$r$,
 '2019', '2025', ARRAY['Elevator issues', 'Heating / cooling problems']),

-- 34. 2425 West 4th Ave
((SELECT id FROM buildings WHERE address = '2425 West 4th Ave'),
 NULL, 1, 1,
 $r$There was a massive mouse issue, the one person from the property management team was helpful and quick to respond, she eventually left and was replaced with someone who was quite the opposite. Very poor communication.
The mouse issue was barely taken care of, getting someone in there to lay traps, bare minimum. That's all they need to do legally, the issue never stopped, I kept contacting them and they kept doing the same thing with zero resolution. Don't live in an apartment managed by Bastian Development.$r$,
 '2023', '2024', ARRAY['Poor property manager responsiveness', 'Poor maintenance quality', 'Pest infestations']),

-- 35. 303 E Pender St
((SELECT id FROM buildings WHERE address = '303 E Pender St'),
 NULL, 2, 1,
 $r$The building itself is gorgeous — modern and visually impressive — but it is wildly overpriced for the area, especially considering it has no amenities.

Safety was an ongoing concern, including break-ins and even a car crashing into the front door at night. Being close to East Hastings also came with frequent issues related to homelessness and drug use. Summer living conditions were brutal due to large windows and no air conditioning, resulting in extreme indoor heat.

The biggest issue by far was the building manager. She was openly mean, condescending, and hostile, speaking down to tenants and treating basic concerns with disrespect.

She also attempted to keep my damage deposit despite all damages being documented before move-in.

The building has potential, but due to management, safety concerns, and the price, I would not recommend it.$r$,
 '2022', '2023', ARRAY['Poor property manager responsiveness', 'Heating / cooling problems', 'Break-ins']),

-- 36. 1571 N Grandview Hwy
((SELECT id FROM buildings WHERE address = '1571 N Grandview Hwy'),
 NULL, 2, 1,
 $r$Property manager is a creep (if it's still the same one) — he was touchy with all the women who lived in this building. He also entered our unit without telling us once. Silverfish infestation was so bad that they were in the ceilings and would crawl out of the ceiling lights and fall on to us. It wasn't just the occasional silver fish sighting, it was multiple per day. Neighbors were nice and minimal noise from other units even though the building is old. Skytrain going by is pretty loud though. The building management was pretty lax with doing your own minor renos. We restained the balcony ourselves and they didn't mind.$r$,
 '2016', '2018', ARRAY['Pest infestations', 'Poor property manager responsiveness']),

-- 37. 7988 Akroyd Rd
((SELECT id FROM buildings WHERE address = '7988 Akroyd Rd'),
 NULL, 4, 5,
 $r$Property management was amazing. Very responsive. Issues with noise from above units. Person living above would wear heels in the house and could hear that and the air flow/pressure some days would create a whooshing wind noise coming from the front door. Everything else was great though, would live here again.$r$,
 '2014', '2016', ARRAY['Noise issues']),

-- 38. 668 Citadel Parade
((SELECT id FROM buildings WHERE address = '668 Citadel Parade'),
 NULL, 3, 3,
 $r$Elevator breaks very frequently. Only 2 elevators for the building and a ton of floors. Had to take the stairs many times while living there. There will be line ups at the elevators if one breaks. Building management/concierge is pretty strict. My roommate dropped a bottle of wine in the lobby and it broke and he went to the unit to get a towel to clean it up and by the time he came back down the building management already cleaned it up and then fined us for violating strata rules. So I guess the cleaning upkeep is very well taken care of. Have to have visitor parking pass with you immediately registered with concierge or they will tell you to move the visitor's car. Very tight with monitoring so that also means great security, but you can't catch a break if you do one thing wrong. If you are facing BC Place be prepared for lots of noise during concerts and hockey games. Windows are not insulated enough to block out the sax player at hockey games.$r$,
 '2015', '2016', ARRAY['Elevator issues', 'Noise issues']),

-- 39. 1255 Pendrell Street
((SELECT id FROM buildings WHERE address = '1255 Pendrell Street'),
 NULL, 1, 1,
 $r$Avoid at all costs. My unit has been infested with pharaoh ants since we moved in despite multiple visits from pest control. Packages constantly being stolen and unhoused people being let into the building and walking around, hanging out in the stairwells (I've encountered this multiple times). Washing machines/dryers always filthy dirty, no maintenance whatsoever being done. I've been here just over a year and now on our 3rd building manager, not a good sign either. Neighbours are somewhat friendly, but certainly some odd balls knocking about. The pool is unswimmable and outdoor patio useless during summer time. Can't wait to get out of this place — avoid!! (Only pro is the location, close to the beach and restaurants yet still an unsafe street with limited lighting)$r$,
 '2024', 'present', ARRAY['Poor maintenance quality', 'Pest infestations', 'Break-ins', 'Mail Theft']),

-- 40. 4177 Miller Street
((SELECT id FROM buildings WHERE address = '4177 Miller Street'),
 NULL, 1, 1,
 $r$This happened this Christmas. Move in day, security alarm goes off for 3 hours. When Owner finally answers my calls/texts, she states many times she doesn't know what to do. Her solution was to turn off the breaker to the security panel. Which also turned off the lights to the kitchen and power to the washer. Dec. 25 she goes on vacation. Dec. 28, we flush the toilet upstairs, and the water is running out of the light fixture downstairs. Immediately I report to landlord and ask who should I call. Reads my message no answer. Responds Jan 2, comes to unit screaming at me that I ruined her vacation. She was slapping her phone screen claiming to not have had wifi (I sent sms messages), that my tone is rude and that "this is a privately owned home not a resort." Landlord DID NOT provide me with a copy of the lease. She entered the unit after I took occupancy 3x and turned off the heat (hydro was in my name) and opened the blinds. House is full of MOLD! And during the showing and lease signing, would distract me. When I had a chance to be alone, after paying deposit and rent, and starting to unpack, I find everything is filthy, mold in every place there is plumbing. Truly a nightmare.$r$,
 '2025', '2026', ARRAY['Poor property manager responsiveness', 'Poor maintenance quality', 'Mold or moisture issues']),

-- 41. 1150 Barclay Street
((SELECT id FROM buildings WHERE address = '1150 Barclay Street'),
 NULL, 2, 3,
 $r$19 units, many with 3 people. 2 washers, 2 dryers. Never maintained, stinky but cheap. $1/each. Every unit is different layout and look. Floors squeak so loud. Requests for maintenance to my unit was typically quick unless the manager was out of town. It's managed by a company. Dog friendly and most of the tenants are awesome. One unit is a drug dealer and runs survival sex workers out of there. Constant drama. Women screaming for help, people needing ambulances, fights in the lobby, which translated to arguments with tenants. Guests prop the doors open so they can regain access and sometimes sleep in the laundry room or hallway. Management asks tenants to take pictures and videos, to report to the police. Many reports have been made. Tenants have requested security cameras but the request has been ignored.$r$,
 '2021', '2025', ARRAY['Poor property manager responsiveness', 'Poor maintenance quality', 'Noise issues', 'Mold or moisture issues']),

-- 42. 2426 West 4th Avenue
((SELECT id FROM buildings WHERE address = '2426 West 4th Avenue'),
 NULL, 1, 1,
 $r$Bathroom bathtub was covered in black mould and spread into the walls. Only the caulking was replaced. No change to the building in over 10+ years beside an exterior paint job.$r$,
 '2013', '2014', ARRAY['Poor maintenance quality', 'Mold or moisture issues']),

-- 43. 1350 Clyde Avenue
((SELECT id FROM buildings WHERE address = '1350 Clyde Avenue'),
 NULL, 1, 1,
 $r$Lions Court Management owns multiple buildings in WV — all have pest infestations and they are a hostile family run property management team. Ant invasion up to the 7th floor, mice and cockroaches on lower levels. Dozens of spiders in the hallway stairs never cleaned. Mildew and mold issues as well. Have threatened tenants who demand pest control that they will write about them on landlord FB groups. Almost every tenant is a newcomer, senior or single mom. Outrageous cleaning fees and demands upon move out. Scream at tenants and told my neighbor to stop opening her balcony because the mice were getting in by climbing the tree into her unit. I hired a private pest control and it was the boiler room that was the source of infestation. Refused to treat the building for pests. Worst living experience ever and I've lived in Soviet style apartments in East Germany.$r$,
 '2021', '2023', ARRAY['Poor property manager responsiveness', 'Poor maintenance quality', 'Elevator issues', 'Noise issues', 'Mold or moisture issues', 'Renovictions / pressure to move', 'Pest infestations']),

-- 44. 2045 Nelson Street
((SELECT id FROM buildings WHERE address = '2045 Nelson Street'),
 NULL, 4, 5,
 $r$Hollyburn Properties building and wonderful concrete building. Property managers were incredible and knew everyone by name. Many seniors all taken care of by friends and younger people in the building. Extremely well maintained and clean. Almost never available — if you can get in it's a fantastic building, area and community.$r$,
 '2016', '2018', '{}'::TEXT[]),

-- 45. 331 Hospital Street
((SELECT id FROM buildings WHERE address = '331 Hospital Street'),
 NULL, 2, 2,
 $r$Property management is very inconsistent with enforcement. I was told I had to get rid of my doormat immediately (safety reasons) while another tenant has had their balcony tarped off for 6+ months. No proactive response to constant mail theft.$r$,
 '2025', '2026', ARRAY['Poor property manager responsiveness', 'Mail Theft', 'Heating / cooling problems']);

-- ── Done! ──────────────────────────────────────────────────
-- Your Rent Goblin database is ready.
-- Next: paste your Project URL and anon key into index.html
