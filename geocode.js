const https = require('https');
const fs = require('fs');

const buildings = [
  { address: "2623 Burleigh Avenue", city: "Port Coquitlam, BC" },
  { address: "803 Village Dr", city: "Port Coquitlam, BC" },
  { address: "611 E 7th Ave", city: "Vancouver, BC" },
  { address: "938 Smithe St", city: "Vancouver, BC" },
  { address: "1225 W 14th Ave", city: "Vancouver, BC" },
  { address: "1275 Pacific Street", city: "Vancouver, BC" },
  { address: "5628 Birney Avenue", city: "Vancouver, BC" },
  { address: "1001 Richards St", city: "Vancouver, BC" },
  { address: "143 17th Street East", city: "North Vancouver, BC" },
  { address: "2086 2nd Ave West", city: "Vancouver, BC" },
  { address: "2272 Dundas St", city: "Vancouver, BC" },
  { address: "928 Beatty St", city: "Vancouver, BC" },
  { address: "175 14th St W", city: "North Vancouver, BC" },
  { address: "1395 Beach Ave", city: "Vancouver, BC" },
  { address: "1635 West 12th Avenue", city: "Vancouver, BC" },
  { address: "3755 W 6th Ave", city: "Vancouver, BC" },
  { address: "2225 West 8th Avenue", city: "Vancouver, BC" },
  { address: "1225 Pendrell St", city: "Vancouver, BC" },
  { address: "1111 Pacific Street", city: "Vancouver, BC" },
  { address: "1643 E 3rd Ave", city: "Vancouver, BC" },
  { address: "3755 Cambie Street", city: "Vancouver, BC" },
  { address: "1515 West 57th Ave", city: "Vancouver, BC" },
  { address: "933 Seymour St", city: "Vancouver, BC" },
  { address: "11308 Regal Drive", city: "Surrey, BC" },
  { address: "1636 Haro St", city: "Vancouver, BC" },
  { address: "1029 East 12th Ave", city: "Vancouver, BC" },
  { address: "6688 120th St", city: "Surrey, BC" },
  { address: "125 Milross Avenue", city: "Vancouver, BC" },
  { address: "1738 Alberni Street", city: "Vancouver, BC" },
  { address: "1345 W 4th Ave", city: "Vancouver, BC" },
  { address: "1221 Bidwell Street", city: "Vancouver, BC" },
  { address: "2425 West 4th Ave", city: "Vancouver, BC" },
  { address: "303 E Pender St", city: "Vancouver, BC" },
  { address: "1571 N Grandview Hwy", city: "Vancouver, BC" },
  { address: "7988 Akroyd Rd", city: "Richmond, BC" },
  { address: "668 Citadel Parade", city: "Vancouver, BC" },
  { address: "1255 Pendrell Street", city: "Vancouver, BC" },
  { address: "4177 Miller Street", city: "Vancouver, BC" },
  { address: "1150 Barclay Street", city: "Vancouver, BC" },
  { address: "2426 West 4th Avenue", city: "Vancouver, BC" },
  { address: "1350 Clyde Avenue", city: "West Vancouver, BC" },
  { address: "2045 Nelson Street", city: "Vancouver, BC" },
  { address: "331 Hospital Street", city: "New Westminster, BC" }
];

function geocode(query) {
  return new Promise((resolve, reject) => {
    const url = `https://nominatim.openstreetmap.org/search?q=${encodeURIComponent(query)}&format=json&limit=1&countrycodes=ca`;
    const options = {
      headers: { 'User-Agent': 'RentGoblin/1.0 (rent-goblin-geocoder)' }
    };
    https.get(url, options, (res) => {
      let data = '';
      res.on('data', c => data += c);
      res.on('end', () => {
        try {
          const results = JSON.parse(data);
          if (results.length > 0) {
            resolve({ lat: parseFloat(results[0].lat), lng: parseFloat(results[0].lon) });
          } else {
            resolve(null);
          }
        } catch (e) { reject(e); }
      });
    }).on('error', reject);
  });
}

function sleep(ms) { return new Promise(r => setTimeout(r, ms)); }

async function main() {
  const coords = {};
  for (let i = 0; i < buildings.length; i++) {
    const b = buildings[i];
    const query = `${b.address}, ${b.city}, Canada`;
    process.stdout.write(`[${i+1}/${buildings.length}] ${b.address}... `);
    try {
      const result = await geocode(query);
      if (result) {
        coords[b.address] = result;
        console.log(`${result.lat}, ${result.lng}`);
      } else {
        // Try with just city
        const result2 = await geocode(`${b.address}, ${b.city.split(',')[0]}, Canada`);
        if (result2) {
          coords[b.address] = result2;
          console.log(`(retry) ${result2.lat}, ${result2.lng}`);
        } else {
          console.log('NOT FOUND');
        }
      }
    } catch (e) {
      console.log(`ERROR: ${e.message}`);
    }
    await sleep(1100); // Nominatim rate limit: 1 req/sec
  }

  fs.writeFileSync('./coords.json', JSON.stringify(coords, null, 2));
  console.log(`\nDone! Geocoded ${Object.keys(coords).length}/${buildings.length} buildings.`);
}

main();
