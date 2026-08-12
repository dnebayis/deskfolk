# Deskfolk — Objektif Sistem Analizi ve Q&A

Bu belge, kaynak kodun (17 kontrat) ve `46630` testnet üzerindeki canlı durumun
incelenmesine dayanır. Amaç pazarlama değil; mantık hatalarını, gereksiz karmaşıklığı
ve ekonomik kırılganlıkları objektif olarak ortaya koymaktır.

## 1. Sistemin özeti (mekanik)

- **NFT**: 4.444 arz, 0.00055 ETH mint, cüzdan başına 2. Seed mint+1 blok sonra,
  `finalizeSeed` ile izinsiz (permissionless) finalize edilir.
- **Aktivasyon**: 22.500 DESK yakılarak 5 ETF mandate'inden biri seçilir. Rebalance
  5.625 DESK + 30 gün cooldown.
- **RevenueRouter**: creator'ın yönlendirdiği gelir 60/25/7/3/5 → ETF alımı / ekip /
  AMM rezervi / loan rezervi / operasyon. Aktif NFT yoksa ETF payı operasyona kayar.
- **ETFRewardVault**: lane başına index tabanlı getiri dağıtımı; getiri ETF varlık
  token'ı (SGOV/SPY/QQQ/SOXX/SLV) olarak ödenir, DESK olarak değil.
- **DeskAMM**: sabit fiyat. BASE_PRICE 15.000 DESK. Satış ücreti 600, random alım 600,
  specific alım 1.200. Aktif NFT satarsan **14.400 DESK** alırsın; alım 15.600/16.200
  DESK. Ücret dağılımı: %70 staker, %10 creator, %20 AMM rezervinde kalır.
- **DeskLoanVault**: principal 7.500 DESK, APR %15, origination %0.5, grace 3 gün,
  süre 7/14/30 gün. Default → NFT AMM'ye 14.400'e satılır.
- **DeskStakingVault**: NFT stake, 24 saat çekim cooldown'u, AMM/loan ücretlerinden DESK
  ödülü.

## 2. Mantık hataları ve gereksizlikler (objektif)

### 2.1 Kritik: Aktivasyon maliyeti > AMM taban fiyatı ("underwater floor")
AMM'ye satış **yalnızca aktif NFT** ile yapılabilir. Aktivasyon 22.500 DESK yakar, AMM
ise herhangi bir NFT için sabit **14.400 DESK** öder. Yani AMM tabanı bir mint'çi için
asla kârlı bir çıkış değildir; sadece zaten aktive edilmiş bir NFT'yi **8.100 DESK
zararına** geri döndürür. "AMM likidite tabanı sağlar" anlatısı ekonomik olarak
boşa çıkar — taban, ona ulaşmak için gereken yakımdan düşüktür.

### 2.2 Kritik: DESK'in fiyat kaynağı yok
Sabit 1B arz, ancak repoda DESK/ETH veya DESK/USD likidite havuzu yok. RevenueRouter
quoteToken→DESK buyback'i bir swap adapter üzerinden yapıyor, ama testnette adapter
mock. Tüm "taban", "getiri" ve "kâr" hesapları DESK cinsinden ifade ediliyor; DESK'in
kendisi bir dış değere bağlanmadıkça kullanıcı kârı ölçülemez. Bu, sistemin en büyük
açık ekonomik varsayımıdır — kontratlar bunu **çözmüyor**, dışarıdan getirilmesi
gerekiyor.

### 2.3 Loan aslında dolambaçlı bir "iskontolu satış"
Default senaryosunda borçlu: 7.462,5 (borç) + 6.750 (likidasyon iadesi) = 14.212,5 DESK
alır, NFT'yi kaybeder. Bu, NFT'yi doğrudan AMM'ye satmaktan (14.400) yalnızca ~187 DESK
daha kötü. Loan ucuz kısa vadeli likidite olarak mantıklı (LTV ~%52), ama "teminatlı
kredi" olarak katma değeri sınırlı: default yolu doğrudan satışa neredeyse eşdeğer.

### 2.4 ETF ödül sistemi aşırı mühendislik
5 lane, lane başına index, suspend/resume, ve yalnızca likidasyon kenar durumunda
kullanılan deferred `claimableCredit`/`creditToken` yolu. Tek havuzlu bir getiri
paylaşımı aynı işlevi görürdü. Fazladan karmaşıklık = daha geniş saldırı yüzeyi, daha
yüksek gaz ve bakım maliyeti.

### 2.5 Random-buy makinesi marjinal fayda için ağır
Her NFT aynı fiyat; AMM her NFT için aynı ödemeyi yapıyor. "Random" ile "specific"
arasındaki tek gerçek fark ücret (600 vs 1.200 DESK). Commit-reveal + selectionBlock +
finalizer ödülü (10 DESK) + rezerve envanter mantığı, 600 DESK'lik iskonto için
orantısız karmaşık. NFT'ler ekonomik olarak birbirinin aynı olduğundan "adil rastgele
seçim" güvencesinin ekonomik değeri düşük.

### 2.6 Erken dönem gelir dağılımı holder aleyhine
`totalAccruing == 0` iken ETF payı operasyona kayıyor (mantıklı bir emniyet). Ama bu,
az sayıda aktif NFT olan erken dönemde gelirin %65+'ının ekip+operasyona gitmesi
demek. Holder'ın getiri görmesi ancak yeterli aktif taban oluştuktan sonra başlıyor —
"soğuk başlangıç" (cold-start) problemi.

### 2.7 Küçük notlar
- `finalizeSeed`: 256 blok sonra `blockhash` sıfır dönerse deterministik fallback
  devreye giriyor → seed tahmin edilebilir olur. Ancak kişi kendi seed'ini
  değiştiremez; sömürülebilir değil, kozmetik.
- Alım fonksiyonları `opened` bayrağını kontrol etmiyor. Envanter yalnızca `sellNFT`
  (opened=true yapar) ile dolduğu için pratikte tutarlı — gereksiz ama zararsız
  gevşeklik.
- Sabit fiyatlı AMM: satışlar >> alımlar olursa rezerv tükenir (1.5M / ~14.9k ≈ ~100
  satış). Sabit fiyatlı NFT-AMM'lerin bilinen kırılganlığı; dinamik fiyatlama yok.

## 3. Doğru/güçlü tasarlanmış yanlar (denge için)

Güvenlik mühendisliği ciddiye alınmış:
- Her yerde ReentrancyGuard; custody'ye bağlı modül yetkileri.
- Permissionless finalizer'lar (holder olumsuz sonucu bastıramaz).
- Slippage + quote-age (bayat fiyat) kontrolleri, atomik `harvestAll`.
- `notifyReward`'da fee-on-transfer'a karşı balance-diff ölçümü.
- Zero-staker durumunda ücret muhasebesi (`undistributed`) — ödül kaybolmuyor.
- Çekirdek muhasebe non-upgradeable; adapter değişimi timelock'a bağlı.

## 4. Q&A

**S: Sistem çalışır durumda mı?**
C: Evet. Mekanik olarak eksiksiz ve zincirde kanıtlandı: reveal ×2, activate ×2, AMM
sat+geri al round-trip ve stake+claim akışları `46630` üzerinde başarıyla yürüdü; DESK
muhasebesi kuruşu kuruşuna tutuyor. 23 Foundry testi + fuzz kampanyası geçiyor.

**S: Sistemin geleceği var mı?**
C: Teknik temel sağlam. Ancak ekonomik sürdürülebilirlik iki **dış** koşula bağlı ve
kontratlar bunları garanti etmiyor: (1) DESK'e gerçek bir piyasa fiyatı/likidite,
(2) creator'ın sürekli ve anlamlı büyüklükte gerçek gelir yönlendirmesi. Bu haliyle
kapalı bir DESK döngüsü — dış gelir ve dış likidite olmadan "getiri" sembolik kalır.

**S: Kullanıcılar kazanç sağlar mı?**
C: Yalnızca ETF getirisinin (gerçek gelirden) zaman içinde aktivasyon yakımı (22.500
DESK) + mint maliyetini, DESK'in piyasa değeri cinsinden aşması hâlinde. Model özünde
"revenue-share için token yak" (bonding/subscription) modeli: kullanıcı 22.500 DESK'i
kalıcı yakarak creator gelir akışının bir payını satın alır. Bu model **çalışabilir**,
ama başarısı tamamen creator gelirinin büyüklüğüne ve DESK'in değerine bağlı —
protokolün kendisi kâr üretmiyor, sadece dağıtıyor.

**S: En acil düzeltilmesi gereken tek şey nedir?**
C: DESK için bir değer/likidite kaynağı ve aktivasyon-maliyeti ile AMM-tabanı
arasındaki ters ilişki (2.1 + 2.2). Bu ikisi çözülmeden ekonomik anlatı tutarsız kalır.

## 5. Canlı akış durumu (2026-08-12, ~blok 99939405)

Tam ekonomik döngü mevcut suite üzerinde yürütüldü ve `docs/` gerçek duruma göre
senkronlandı:

- Tester (#1/#2): reveal ×2, activate ×2 (#1→SGOV, #2→SPY), AMM sat + specific al, stake,
  staking claim. DESK 100.000 → 54.460 (muhasebe kuruşu kuruşuna doğrulandı).
- Deployer (#3/#4): mint + reveal + activate (#3→QQQ, #4→SOXX); loan borrow→repay (tam
  döngü); #3 üzerinde açık loan (likidasyon testi için); mock gelir route → harvestAll →
  holder claim (#3=150 QQQ, #4=150 SOXX).
- Zaman-kilitli açık pozisyonlar: #3 (açık loan, ~2026-08-22 likidasyon), #4 (aktif, ~30g
  rebalance), #1 (staked, tester `startWithdrawal` + 24h). #1'de 150 SGOV + ~67.6 DESK,
  #2'de 150 SPY claim edilmeyi bekliyor.

Bu bölüm ilk analiz turunda tespit edilen "doküman ↔ zincir tutarsızlığı"nı da kapatır:
dokümanlar artık dört-NFT'li gerçek duruma göre günceldir.
