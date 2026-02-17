const fs = require('fs');
const raw = fs.readFileSync('./Apartment Review Intake Form (Responses) - Form Responses 1.csv', 'utf8');

// Simple CSV parser that handles quoted fields with commas/newlines
function parseCSV(text) {
  const rows = [];
  let row = [];
  let field = '';
  let inQuotes = false;

  for (let i = 0; i < text.length; i++) {
    const ch = text[i];
    if (inQuotes) {
      if (ch === '"' && text[i + 1] === '"') {
        field += '"';
        i++;
      } else if (ch === '"') {
        inQuotes = false;
      } else {
        field += ch;
      }
    } else {
      if (ch === '"') {
        inQuotes = true;
      } else if (ch === ',') {
        row.push(field.trim());
        field = '';
      } else if (ch === '\n' || (ch === '\r' && text[i + 1] === '\n')) {
        row.push(field.trim());
        if (row.some(f => f)) rows.push(row);
        row = [];
        field = '';
        if (ch === '\r') i++;
      } else {
        field += ch;
      }
    }
  }
  if (field || row.length) {
    row.push(field.trim());
    if (row.some(f => f)) rows.push(row);
  }
  return rows;
}

const allRows = parseCSV(raw);
const header = allRows[0];
const data = allRows.slice(1);

const reviews = [];
for (const r of data) {
  while (r.length < 10) r.push('');
  const address = r[3].trim();
  const review = r[4].trim();
  if (!address || !review) continue;

  let overall = parseInt(r[5]);
  if (isNaN(overall)) overall = null;
  let pm = parseInt(r[6]);
  if (isNaN(pm)) pm = null;

  const issues = r[7] ? r[7].split(',').map(s => s.trim()).filter(Boolean) : [];
  const moveIn = r[8] ? r[8].trim() : '';
  const moveOut = r[9] ? r[9].trim() : '';

  reviews.push({ address, city: r[2].trim(), review, overall, pm_rating: pm, issues, move_in: moveIn, move_out: moveOut });
}

fs.writeFileSync('./reviews.json', JSON.stringify(reviews, null, 2));
console.log(`Parsed ${reviews.length} reviews`);
