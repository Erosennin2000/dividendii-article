import React from 'react'
import FeeCalc from '../../components/FeeCalc.jsx'
import { useStore } from '../../store/store.jsx'
import { SITE, upfrontWithVat, successFeeWithVat } from '../../site.js'
import { usePageMeta } from '../../lib/pageMeta.js'

export default function Pricing() {
  const { state } = useStore()
  const s = state.settings
  usePageMeta({ title: 'Pricing and how we make money | Dividendii', description: 'Sending your forms costs ₦150 + 7.5% VAT per company. Then 5% (plus VAT) of what is recovered, only when you are paid. See every charge.' })
  return (
    <>
      <div className="wrap page-hero"><h1>What it costs, and how we make money.</h1><p>No subscriptions, no hidden charges. Two sources of revenue, both listed here.</p></div>
      <section className="block alt"><div className="wrap">
        <div className="pricing" style={{ marginTop: 0 }}>
          <div className="tablebox"><table className="ptable"><thead><tr><th>Service</th><th>What you pay</th><th>Example</th></tr></thead><tbody>
            <tr><td>Dividend check and recovery</td><td>₦{SITE.upfront} per company you list, plus 7.5% VAT (₦{upfrontWithVat()}), paid through our payment gateway when you send your forms. Then {SITE.success}% of what's recovered, plus 7.5% VAT on that fee, paid by you only once the money is in your bank. The start fee is not refunded once your forms have been sent.</td><td className="muted">Recover ₦100,000 from one company: you pay ₦{upfrontWithVat()} to start and ₦{successFeeWithVat(100000).total.toLocaleString('en-NG')} when you are paid, so you keep ₦{(100000 - upfrontWithVat() - successFeeWithVat(100000).total).toLocaleString('en-NG')}</td></tr>
            <tr><td>Buying and selling shares</td><td>{(s.commission * 100).toFixed(2)}% commission plus statutory charges</td><td className="muted">SEC {(s.secFee * 100).toFixed(2)}%, NGX {(s.ngxFee * 100).toFixed(2)}%, CSCS {(s.cscsFee * 100).toFixed(2)}%, stamp duty {(s.stampDuty * 100).toFixed(3)}%, VAT {(s.vat * 100).toFixed(1)}% on fees</td></tr>
          </tbody></table></div>
          <FeeCalc />
        </div>
        <div className="sechead" style={{ marginTop: 64 }}><h2>How we make money</h2><p>Two ways. Fees for recovering your dividends (the start fee to send your forms, then the success fee when you are paid), and brokerage commission once investing opens. We do not sell your data.</p></div>
      </div></section>
    </>
  )
}
