// Facts shown across the public site. Change them here and every page follows.
export const SITE = {
  brand: 'Dividendii',
  community: 'https://community.dividendii.com', // the Members' Room (forum)
  legal: 'Dividendii Limited',
  rc: 'RC 10023264',
  address: '10 Ahmadu Bello Street, Victoria Island, Lagos',
  phone: '+234 909 502 3263',
  phoneTel: '+2349095023263',
  whatsapp: 'https://wa.me/2349095023263',
  email: 'support@dividendii.com',
  hours: '9am to 5pm, Monday to Friday',
  upfront: 150,            // naira per company, before VAT
  vat: 0.075,
  success: 5,              // percent of money recovered
  reply: 'within 24 hours',
}
export const upfrontWithVat = () => Math.round(SITE.upfront * (1 + SITE.vat) * 100) / 100
// What the 5% costs once VAT on it is added, on a given amount recovered. Rounded to the kobo.
export const successFeeWithVat = (recovered) => { const fee = Math.round(recovered * SITE.success) / 100; const vat = Math.round(fee * SITE.vat * 100) / 100; return { fee, vat, total: Math.round((fee + vat) * 100) / 100 } }
// One plain sentence about the fees, used wherever a page needs to say what it costs.
export const FEE_STORY = () => `₦${SITE.upfront} + ${SITE.vat * 100}% VAT per company to send your forms, then ${SITE.success}% (plus VAT) only when your dividends are paid`

// Version and date of each legal document on the Legal page. The Check app (lib/site.ts) has the same table and saves
// the terms and privacy versions with every submission as proof of what the person agreed to. Change both together.
export const LEGAL_VERSIONS = {
  terms: { version: '1.1', date: '2026-11-23' },
  privacy: { version: '1.1', date: '2026-11-23' },
  risk: { version: '1.1', date: '2026-11-23' },
  cookies: { version: '1.0', date: '2026-11-11' },
  complaints: { version: '1.0', date: '2026-11-11' },
}
export const legalDateLong = (iso) => new Date(iso + 'T12:00:00Z').toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC' })

// Set to true once your lawyer has approved the pages in src/pages/site/Legal.jsx. It removes the "draft" banner there.
export const LEGAL_REVIEWED = false
