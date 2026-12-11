# Atomic Trading Engine - Multi-Broker Universal Bot

> **Arsitektur**: Broker-Normalized Expectancy & Adaptive Risk Engine
> **Filosofi**: 1 File = 1 Fungsi | Tanpa Duplikasi | 100% Atomic
> **Platform**: MetaTrader 5 (MQL5)

## Struktur Direktori

```
AtomicTradingEngine/
├── AtomicUniversalBot.mq5          # Orchestrator utama (hanya #include + state EA)
└── include/
    ├── Foundation/                 # Pilar 0: Fondasi Matematika
    │   └── CalcNetExpectancy.mqh       # E_net = (W*R_win) - (L*R_loss) - C_broker/1R
    │
    ├── Broker_Normalizer/          # Pilar 1: Normalisasi Broker, Pair & Biaya
    │   ├── GetBrokerPipSize.mqh        # P_size (3/5-digit vs 2/4-digit)
    │   ├── GetBrokerPipValue.mqh       # V_pip = (TickValue/TickSize) * P_size
    │   ├── GetBrokerSpreadPips.mqh     # Spread = (Ask-Bid)/P_size
    │   ├── GetBrokerCommissionPips.mqh # Komisi_pips = USD/V_pip
    │   └── GetBrokerTotalCostPips.mqh  # C_pips = Spread + Komisi + Slippage
    │
    ├── TF_Scaler/                  # Pilar 2: Penyesuaian Timeframe Logaritmik
    │   ├── GetTFRatio.mqh              # TF_Ratio = Detik(TF)/300
    │   ├── GetSLMultiplier.mqh         # multSL = max(1.2, 1.4 + 0.15*ln(TF_Ratio))
    │   ├── CalcDynamicSLPips.mqh       # SL = max(3*C_pips, ATR_pips*multSL)
    │   └── CalcDynamicTPPips.mqh       # TP = 1.6*SL + C_pips (RR bersih 1.6:1)
    │
    ├── Equity_Risk_Decay/          # Pilar 3: Penyesuaian Modal
    │   └── GetEquityRiskPct.mqh        # Decay: <$250=3%, <$1K=2%, <$10K=1.25%, >=$10K=0.75%
    │
    ├── Leverage_Lot/               # Pilar 4: Dual-Mode Lot & Leverage Cap
    │   ├── CalcRiskBaseLot.mqh         # Lot_Base = Equity*R% / (SL_pips * V_pip)
    │   ├── CalcMarginCapLot.mqh        # Lot_Cap = FreeMargin*0.30 / MarginPer1Lot
    │   ├── NormalizeLotStep.mqh        # floor(Lot/Step)*Step
    │   └── ClampLotToBroker.mqh        # max(VolumeMin, min(VolumeMax, Lot))
    │
    ├── Signal_Engine/              # Pilar 5: Gerbang Kualitas & Pemicu Arah
    │   ├── CalcKaufmanER.mqh           # ER_10 = |Direction| / Volatility
    │   ├── CheckBrokerMarketGate.mqh   # ER>=0.30 & C/ATR<=0.22 & Range/ATR<=2.8
    │   ├── ResolveHTF.mqh              # Auto-select HTF (6x-12x LTF)
    │   ├── CheckBuySignal.mqh          # Trend HTF + Pullback Bullish Breakout
    │   └── CheckSellSignal.mqh         # Trend HTF + Pullback Bearish Breakout
    │
    └── Weekly_Ratchet/             # Pilar 6: Asymmetric Exit & Profit Lock
        ├── CheckTimeDecayCut.mqh       # Tutup paksa jika bar-2 masih rugi
        ├── CalcBreakEvenSL.mqh         # SL_BE = Entry +/- (C_pips+0.5)*P_size
        ├── GetMondayEquity.mqh         # Snapshot equity Senin 00:00
        ├── CheckWeeklyFloorHit.mqh     # Floor 75% dari peak mingguan
        └── CheckWeeklyLossLimit.mqh    # Halt jika loss mingguan >= -6%
```

## Aturan Atomic (Wajib Dipatuhi)

1. **1 file .mqh = 1 fungsi** - tidak ada file berisi lebih dari satu fungsi atomic.
2. **Tidak duplikasi** - 25 file, 25 fungsi unik (terverifikasi via grep).
3. **Header guard** - setiap file dilindungi `#ifndef __NAMA_FILE_MQH__`.
4. **Tidak ada state global di file .mqh** - state EA hanya di `AtomicUniversalBot.mq5`.
5. **Orchestrator murni** - `AtomicUniversalBot.mq5` hanya `#include` + panggilan fungsi, tidak mendefinisikan ulang apapun.

## Cara Instalasi

1. Salin seluruh folder `AtomicTradingEngine` ke `MQL5/Experts/` di data folder MT5 Anda.
2. Atau salin folder `include/` ke `MQL5/Include/` lalu taruh `AtomicUniversalBot.mq5` di `MQL5/Experts/`.
3. Buka MetaEditor (F4 di MT5), compile `AtomicUniversalBot.mq5`.
4. Drag EA ke chart manapun (M5, M15, H1, H4 - auto-adaptif).

## Matriks Adaptasi Lintas Broker

| Skenario                | Broker & Pair                  | Modal | Lev   | Mode Lot      | TF  | Adaptasi Otomatis                                            |
|-------------------------|--------------------------------|-------|-------|---------------|-----|-------------------------------------------------------------|
| Akun Mikro Offshore     | GBPUSD.m 5-digit spread 1.4    | $30   | 1:400 | Dinamis (3%)  | M5  | V_pip=$10, C_pips=1.6, lot=0.01, SL~9 pips, TP~16 pips     |
| Akun ECN Raw Spread     | EURUSD.ecn spread 0.2 + comm $7| $500  | 1:200 | Dinamis (2%)  | M15 | Komisi $7 (0.7 pips) masuk C_pips -> BE menutup komisi     |
| Akun Leverage Ketat     | GBPJPY 3-digit spread 2.2      | $5K   | 1:50  | Dinamis (1.25%)| H1 | P_size=0.01, V_pip Yen real-time, lot dibatasi MarginCap   |
| Akun Modal Besar        | XAUUSD 2-digit contract 100oz  | $25K  | 1:100 | Fixed 0.50   | H4  | Kontrak emas otomatis, lot=0.50, Weekly Ratchet aktif      |

## Input Parameter EA

| Parameter              | Default | Fungsi                                             |
|------------------------|---------|---------------------------------------------------|
| `InpModeLot`           | DINAMIS | Mode lot: Fixed atau Dinamis (risk-based)         |
| `InpFixedLot`          | 0.01    | Lot statis jika Mode=FIXED                        |
| `InpKomisiPerLotUSD`   | 0.0     | Cadangan komisi RT/lot (broker ECN non-auto)      |
| `InpBufferSlipPips`    | 0.3     | Buffer slippage estimasi (pips)                   |
| `InpTargetMingguPct`   | 8.0     | Target profit mingguan aktifkan ratchet (%)       |
| `InpMaxRugiMingguPct`  | 6.0     | Batas rugi mingguan -> halt hingga Senin (%)      |
| `InpMagicNumber`       | 91207   | Magic Number EA untuk identifikasi posisi         |

## Disclaimer Risiko

**Tidak ada rumus matematis yang menjamin profit 100% setiap minggu tanpa risiko.**
Pasar finansial memiliki elemen acak dan fat-tail event yang tak terduga. Sistem ini memaksimalkan konsistensi pertumbuhan mingguan dan menutup celah zero-ruin, tetapi tetap tunduk pada risiko pasar. Uji di akun demo minimal 3 bulan sebelum live trading.
