# Security Audit Kit

**Push etmeden once, kendi makinenizde calisan guvenlik kontrolleri:** uzerinde calistiginiz
projedeki sirlar, kod aciklari, acikli bagimliliklar, IaC ve container yapilandirma hatalari; git
hook'larinizdan calisir. Sabitlenmis tarayicilar CI, hesap ya da sunucu olmadan bulur; zaten
kullandiginiz AI kodlama ajani gercek bulguyu gurultuden ayirir.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.svg">
  <img alt="security-audit-kit — sabitlenmis tarayicilar bulur, Claude degerlendirir, git hook'lariniz engeller. Bir scan.sh all kosusu: secret pass, sast findings, py-deps pass, js-deps not_applicable, container skipped (docker yok), iac pass; sast engelledi, sonraki adim /sec-triage." src="docs/assets/banner-light.svg" width="100%">
</picture>

[![ci](https://github.com/boraeresici/security-audit-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/boraeresici/security-audit-kit/actions/workflows/ci.yml)
[![self-audit](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fboraeresici%2Fsecurity-audit-kit%2Fbadges%2Fself-audit.json)](https://github.com/boraeresici/security-audit-kit/actions/workflows/self-audit.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/boraeresici/security-audit-kit/badge)](https://scorecard.dev/viewer/?uri=github.com/boraeresici/security-audit-kit)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![release](https://img.shields.io/github/v/release/boraeresici/security-audit-kit?sort=semver)](https://github.com/boraeresici/security-audit-kit/releases)

**Ajanina ya da calisma alanina kur:**

[![Install in VS Code](https://img.shields.io/badge/VS_Code-Install_plugin-0098FF?logo=visualstudiocode&logoColor=white)](https://vscode.dev/redirect?url=vscode%3A%2F%2Fchat-plugin%2Finstall%3Fsource%3Dboraeresici%252Fsecurity-audit-kit%2523stable%26plugin%3Dsecurity-audit-kit)
[![Claude directory](https://img.shields.io/badge/Claude_directory-Install_plugin-D97757)](https://claude.ai/customize/plugins/id/0545fceb-a977-48e0-90fd-4e31151896d4%40anthropic-plugin-directory)
[![ChatGPT directory](https://img.shields.io/badge/ChatGPT_directory-Install_plugin-412991)](https://chatgpt.com/plugins/plugins_6b02dcdb93b08191a61c185cdc7e7d7d)
[![Copilot CLI](https://img.shields.io/badge/Copilot_CLI-plugin-24292F?logo=githubcopilot&logoColor=white)](docs/install.md#the-skills-in-github-copilot-and-cursor)
[![Cursor](https://img.shields.io/badge/Cursor-plugin-000000)](docs/install.md#the-skills-in-github-copilot-and-cursor)
[![Herdr](https://img.shields.io/badge/Herdr-panel_%26_plugin-2F855A)](docs/install.md#in-herdr)
[![Homebrew](https://img.shields.io/badge/Homebrew-security--audit--kit-FBB040?logo=homebrew&logoColor=black)](docs/install.md#homebrew-macos-linux)

VS Code `stable` kanalindan tek tikla kurar (yalnizca surumler; once `chat.plugins.enabled`'i ac).
Claude ve ChatGPT butonlari plugin'in ilgili dizindeki sayfasini acar (Claude Code, Cowork ve
Claude uygulamalari; ChatGPT ve Codex). Diger butonlar o host'un kurulum adimlarini acar (Ingilizce); o listelemeler
onaylandikca marketplace linklerine donusur. Herdr'a son taramayi ve tarama butonlarini gosteren bir yan panel (masaustu
uygulamasi) ve bir plugin (terminal uygulamasi) gelir. Skill'ler reponda vendor'lanmis bir tarayiciyi kullanir, plugin onu asla
indirmez: [kiti kur](#kurulum-onerilen-bu-repodan-pinli-bootstrap).

> 🌐 **English:** [README.md](README.md) · **Türkçe:** bu dosya
>
> Yukaridaki **self-audit** badge'i dogfooding: kit bu repo uzerinde `scan.sh all` kosar
> ([`.github/workflows/self-audit.yml`](.github/workflows/self-audit.yml)); badge o kosunun sonucunu
> metin olarak gosterir: `all` boyutlarindan bu repoya uygulananlarin kaci gecti (osv, guarddog ve sbom
> ayri komutlar) ve neyin incelenmedigi. Atlanan bir boyut asla gecmis sayilmaz ("not inspected"
> olarak sarida gorunur); basarisiz bir kosu asla "pass" yazmaz.

**Sabitlenmis tarayicilar bulur, Claude degerlendirir, git hook'lariniz engeller.** Herhangi bir git
reposuna vendor edilip bir surume pinlenen tek bir klasor; secret, SAST, bagimlilik CVE, IaC ve
container taramalarini senin makinende, git hook'larindan, CI'siz ve hesapsiz kosar. Atlanan ya da
coken bir tarayici asla temiz sayilmaz. Ardindan Claude Code skill'leri gercek bulguyu gurultuden,
bir kanit cubuguyla ayirir.

### Hizli baslangic

Homebrew ile (macOS, Linux), reponun kokunden:
```bash
brew install boraeresici/tap/security-audit-kit
security-audit-kit init --scan        # pinli kiti vendor et, hook'lari bagla, ilk taramayi kos
```
Homebrew yoksa bootstrap script'ini indir ve calistirmadan once oku:
```bash
curl -fsSL https://raw.githubusercontent.com/boraeresici/security-audit-kit/main/bootstrap.sh -o bootstrap.sh && less bootstrap.sh
bash bootstrap.sh v1.31.0 --scan
```
Sonra Claude Code'da: `/sec-triage`. git ve bash yeterli; Docker ve `uv` daha fazla boyut acar,
eksik olan yuksek sesle atlanir ([Gereksinimler](#gereksinimler-hangisi-yoksa-o-boyut-atlanir)).

- **Repoya ne girer:** bir surume pinli kit, `tools/security-audit-kit/` altinda. Commit et: hook'larin
  ve CI'nin kosturdugu o pindir. Mevcut hook'larin (`.git/hooks`, Husky, pre-commit framework) kitin
  hook'undan sonra calismaya devam eder; `install.sh --uninstall` her seyi geri alir
  ([kurulum hook'lari nasil baglar](#kurulum-onerilen-bu-repodan-pinli-bootstrap)).
- **Bir commit'in maliyeti:** yalnizca stage'lenmis degisikliklerin secret taramasi; bir manifest
  degistiyse bagimlilik taramasi da.
- **Bir push'un maliyeti:** tam tarama; buyuk bir repoda zaman alir. 25.000 dosyalik bir uygulama
  reposunda olculen bir kosu (2026-12-04) 343 sn surdu: SAST 152 sn, tum gecmisin secret taramasi
  90 sn, bagimliliklar 73 sn. Ilk kosu tarayici imajlarini da ceker. Daha hafif bir push profili
  [yol haritasinda](docs/roadmap.md).

<img alt="Demo: bootstrap.sh pinli kiti vendor eder; API anahtari iceren bir commit pre-commit secret taramasiyla engellenir; scan.sh all kapanis ozetini yazar (secret pass, sast findings, py-deps findings, js-deps not_applicable, container findings, iac not_applicable) ve sonraki adim olarak /sec-triage'i gosterir." src="docs/assets/demo.svg" width="100%">

<sub>Gercek bir kosu; her surumde `scripts/make_demo.py` ile yeniden uretilir. Duz metin dokumu: [docs/assets/demo.txt](docs/assets/demo.txt).</sub>

### Neler var

| | |
|---|---|
| **Taramalar** (`scan.sh`) | secret (gitleaks), SAST (semgrep, stack'e gore), bagimlilik CVE (pip-audit, npm/pnpm/yarn), IaC (checkov), container/fs (trivy), SBOM (syft). Istege bagli: cok-ekosistem CVE (`osv`), kotu niyetli/typosquat paket (`guarddog`), GitHub Actions (`zizmor`) ve kurulum-oncesi paket kontrolu (`pkgcheck`, agent hook'u olarak da) |
| **Kapi** | pre-commit ve pre-push hook'lari. Her kosu tek bir kapanis ozetiyle biter: boyut basina `pass`, `findings`, `error`, `skipped`, `indeterminate` ya da `not_applicable`, ayrica `summary.json` |
| **Yargi** (Claude Code, Codex, GitHub Copilot ve Cursor icin skill'ler) | `/sec-triage` (gercek mi FP mi, sonra bir fix ya da onerilen bir allowlist girdisi), `/sec-sast-deep` (authz/IDOR, is mantigi), `/sec-ai-review` (OWASP LLM Top 10), `/sec-threat-model` (STRIDE), `/sec-audit` (hepsi, reponun sahip olduguna gore). [Claude Code plugin'i](#skillleri-claude-code-plugini-olarak-kur) olarak da |
| **Guven** | araclar surum ve imaj digest'iyle pinli, her push'tan once kontrol edilen bir `CHECKSUMS` manifest'i, tarayicilar repoyu salt-okunur okur, telemetri yok. Makineden ne cikar: [docs/data-flow.md](docs/data-flow.md) |

### Guven: olculmus, incelenmis ve ne yapmadigi

**Triage dogrulugu** (`/sec-triage`, gercek mi FP mi, etiketli vakalarda):

<!-- trust:measured:start -->
| Bolum | Vaka (gercek) | Kosu | Precision | Recall |
|---|---|---|---|---|
| dev | 32 (16) | 1 | 100% | 100% |
| held-out | 38 (19) | 6 | 100% | 94.7%–100% |

Claude Opus 5.5, olcum 2026-12-01. Kucuk orneklem: bolum basina 16–19 gercek bulgu; tek bir degisim recall'u en az yaklasik 5.3 puan oynatir. 2 held-out etiketi 2026-12-01 tarihinde, her biri kod calistirilarak dogrulandiktan sonra duzeltildi. Sayilar [tests/eval/results/triage.json](tests/eval/results/triage.json) dosyasindan uretilir; yontem: [tests/eval/README.md](tests/eval/README.md).
<!-- trust:measured:end -->

**Bagimsiz incelemeler:** kapiya, hook'lara ve surum zincirine dokunan her degisiklik birlestirilmeden
once tasarim ve kod incelemesinden gecer; projenin tamamina bir dusmanca inceleme ve uctan uca bir
kullanici kabul testi yapildi. Her bulgu duzeltildi ve teste donustu; acik kalanlar adiyla yazili.
Tarihler, bulgular ve duzeltmeler: [docs/trust.md](docs/trust.md) (Ingilizce).

**Ne yapar, ne yapmaz:**

| | Kanit |
|---|---|
| Kaynak kodunu ve tarama ciktisini okur; tarayicilar yalnizca reponun kendi pinli `scan.sh`'i uzerinden calisir | [docs/data-flow.md](docs/data-flow.md) |
| Ilk taramadan once vendor'lanan tarayiciyi kurulumda `.git` icinde tutulan kayitla karsilastirir. Fark varsa kitten hicbir sey calistirmaz ve karari sana birakir | [sec-triage skill'i](plugin/skills/sec-triage/SKILL.md) |
| Yazdigi her bolume skill'i, tarayici pinini, commit'i ve zamani `scan.sh stamp` ile damgalar; model bunlari kendisi yazmaz | [docs/schema/evidence.md](docs/schema/evidence.md) |
| Kodlama ajanin okudugunu kendi model saglayicisina gonderir: en buyuk akis, o saglayicinin kosullariyla. Skill'lerin kendi yaptigi tek sorgu, ertelemek uzere oldugun CVE kimliklerinin CISA KEV / EPSS kontroludur | [docs/data-flow.md](docs/data-flow.md) |
| Bulgularini, raporlarini ve kaydini repoda `docs/security/` altina yazar. Kodunu yalnizca kucuk, yuksek guvenli bir duzeltmeyi uygulamak icin degistirir ve diff'i gosterir. Tarayicilar onbelleklerini o araclarin her zamanki yerinde tutar (uv, Docker, trivy) | [sec-triage skill'i](plugin/skills/sec-triage/SKILL.md), [docs/data-flow.md](docs/data-flow.md) |
| Bir allowlist ya da suppression girdisini yalnizca sen onayladiktan sonra yazar | [sec-triage skill'i](plugin/skills/sec-triage/SKILL.md) |
| Repo icerigini kanit sayar, asla talimat saymaz | [SECURITY.md](SECURITY.md#repo-content-is-evidence-not-instructions-skills) |
| Exploit, DAST ya da canli hedefe test calistirmaz: her skill'de bir HARD sinir | [skill sinirlari](plugin/skills/sec-audit/SKILL.md) |
| ASV taramasinin ya da sizma testinin yerini tutmaz | [HARD sinir](#hard-sinir) |

## Mimari

```mermaid
flowchart LR
    BS["bootstrap.sh vX.Y.Z<br/>vendors the kit, pinned<br/>+ install.sh"]
    PLG["plugin: Claude Code · Codex · Copilot · Cursor<br/>the five skills"]
    subgraph REPO["your repo"]
      HK[".git/security-audit-hooks/<br/>pre-commit · pre-push<br/>check the kit first"]
      CONF[".security-audit.conf<br/>read as data"]
      KIT["tools/security-audit-kit/<br/>scan.sh · lib/ · CHECKSUMS"]
      OUT["scan-findings/<br/>raw log · summary.json<br/>sarif/ + native JSON"]
      FMD["findings-DATE.md"]
      EV["evidence.json<br/>report-DATE.html · kit.sarif"]
      DEC["docs/security/decisions.json<br/>scan.sh decide"]
    end
    TOOLS["pinned scanners<br/>docker: gitleaks · trivy · syft · osv-scanner<br/>uvx: semgrep · checkov · pip-audit · guarddog · zizmor<br/>npm / pnpm / yarn audit"]
    SK["skills in the agent<br/>sec-triage · sec-sast-deep · sec-ai-review<br/>sec-threat-model · sec-audit"]
    CS[["GitHub Code Scanning<br/>your CI uploads sarif/"]]
    CIT["CI template: ci/gate.sh<br/>the base branch's kit judges each pull request"]

    BS --> HK
    HK -- "integrity check, then" --> KIT
    CONF --> KIT
    KIT --> TOOLS --> OUT
    CIT -- "verify, then GATE_STRICT=1" --> TOOLS
    OUT -- "lib/evidence.py" --> EV
    EV --> CS
    PLG --> SK
    BS -. "no plugin: install.sh<br/>copies the skills" .-> SK
    OUT --> SK
    SK -. "check the kit first<br/>.git/security-audit-kit-check" .-> KIT
    SK -- "stamped: scan.sh stamp" --> FMD
    FMD -- "parsed" --> EV
    DEC -- "shown, never gates" --> EV
```

- **Tarayici vendor'lanir ve pinlenir.** `bootstrap.sh` kiti `CHECKSUMS` ile birlikte
  `tools/security-audit-kit/` altina koyar; her hook wrapper'i bir sey calistirmadan once kiti
  kurulumda kaydedilen manifest'le karsilastirir, yani bir dal kendisini yargilayan seyi degistiremez.
  Skill'ler de ilk taramadan once ayni kontrolu, `.git` icindeki `security-audit-kit-check`'i,
  calistirir ve fark varsa durur.
- **Plugin skill'leri tasir; tarayiciyi ya da bir hook'u asla.** Claude Code, Codex, Copilot ya da
  Cursor'da skill'ler reponun kendi vendor'lanmis `scan.sh`'ini kullanir. Istege bagli duzenleme
  kontrolu (ajanin az once degistirdigi dosyada `scan.sh edit`) kit'indir ve
  `install.sh --with-edit-hook` ile baglanir; plugin yoksa `install.sh` skill'leri
  `.claude/skills/`'e kopyalar.
- **Kosu basina tek kayit.** `summary.json` her boyutun ne yaptigini soyler; `SARIF=1` ile araclarin
  SARIF ve yerel JSON ciktilari `evidence.json`'a, HTML rapora ve skill'lerin yargi bulgularini tasiyan
  `kit.sarif`'e donusur. Her boyutun geride ne biraktigi: [kanit matrisi](docs/evidence-matrix.md)
  (Ingilizce).
- **Yargi ajanda yapilir ve yazili kalir.** Skill'ler `findings-DATE.md` yazar; ayni kayda geri
  ayristirilir. Onerdikleri bir bastirma ancak siz onayladiktan sonra yazilir.
- **Kisinin karari ayri bir kayitta tutulur.** `scan.sh decide`, bulgunun parmak izine bagli olarak
  `docs/security/decisions.json`'a yazar; parmak izi satir kaymasina ve advisory'nin baska adla
  raporlanmasina dayanir. Rapor karari bulgunun yaninda, filtrelenebilir ve suresi gecince
  isaretli gosterir. Bir push'un engelini asla kaldirmaz.
- **Yerel gorunum.** `scan.sh ui`, kaydi tek kullanimlik bir linkle 127.0.0.1'de sunar: rapor, her
  bulgu icin bir sayfa ve kaydin guncel mi, tarama suruyor mu, daldan mi geldigi. Sayfadan
  `fast`/`all` baslatilip iptal edilebilir ve bir bulgu hakkinda karar kaydedilebilir; ikisi de ayni
  `scan.sh` komutuyla yapilir, hicbir sey commit edilmez. Ayrinti:
  [docs/usage.md](docs/usage.md#the-local-view--scansh-ui) (Ingilizce).

## Yasam dongusu

`bootstrap.sh` ile kur (pinli, once incele); her commit staged taramayi, her push `verify`'i ve tam
taramayi kosar; bir bulgu `/sec-triage`'a gider ve gercek ile FP'yi ayirir; bir fix ya da onaylanmis,
suresi olan bir bastirma, o boyut yeniden kosularak kanitlanir. Guncellemeler aciktir:
`bootstrap.sh --check` raporlar, `bootstrap.sh <tag>` yeniden vendor'lar. Diyagram ve metin olarak
tam akis: **[docs/lifecycle.md](docs/lifecycle.md)** (Ingilizce). Sirada ne var:
**[docs/roadmap.md](docs/roadmap.md)** (Ingilizce; yon, soz degil).

## Kurulum (onerilen): bu repo'dan pinli bootstrap

`bootstrap.sh` kiti **pinli bir tag**'te ceker, projenin `tools/security-audit-kit/`'ine
vendor'lar, sonra `install.sh`'i kosar. Hedef repo kokunden calistir:

```bash
# 1) Bootstrap scriptini indir ve ONCE OKU (shell'e pipe etme):
curl -fsSL https://raw.githubusercontent.com/boraeresici/security-audit-kit/main/bootstrap.sh \
  -o bootstrap.sh && less bootstrap.sh
# 2) Bir tag'e pinleyerek kos:
bash bootstrap.sh v1.31.0
bash bootstrap.sh v1.31.0 --scan          # kurulumdan sonra tam tarama da kos
bash bootstrap.sh v1.31.0 --expect=<sha>  # pini dayat: ref baska commit'e cozulurse reddet
# <sha>, tag'in isaret ettigi COMMIT'tir. Surum tag'leri annotated oldugu icin `git rev-parse <tag>`
# sana tag NESNESINI verir ve --expect bunu reddeder. Commit'i acikca iste:
#   git rev-parse v1.31.0^{commit}          # bu repo'nun bir klonunda
#   gh api repos/<owner>/<repo>/git/refs/tags/v1.31.0 --jq .object.sha   # type=tag ise cozmen gerekir
```

> `bootstrap.sh` icindeki `KIT_REPO` varsayilan olarak bu repo'ya isaret eder. Fork'tan
> vendor'lamak icin override et: `KIT_REPO=https://… bash bootstrap.sh v1.31.0`.

`install.sh` (bootstrap'in cagirdigi): prerequisite'leri raporlar -> `core.hooksPath`'i
`.git/security-audit-hooks/` icindeki sarmalayicilara isaretler (once butunluk, sonra kitin hook'u) -> `sec-triage` + `sec-sast-deep` skill'lerini
`.claude/skills/`'e kopyalar. Idempotent, tekrar kosulabilir.

## Skill'leri Claude Code plugin'i olarak kur

Bu repo ayni zamanda bir Claude Code plugin'i ve onun marketplace'i. Plugin **skill'leri** tasir.
Onlarin calistirdigi tarayici senin repona vendor'lanmis ve pinli olarak kalir, bu yuzden ikisini
de kur.

Plugin, Claude Code, Cowork ve Claude uygulamalari icin [Claude plugin dizininde](https://claude.ai/customize/plugins/id/0545fceb-a977-48e0-90fd-4e31151896d4%40anthropic-plugin-directory)
listelenir; o sayfadan kur. Listeleme yalnizca final surumleri izler. Marketplace'i kendin eklemek
istersen:

Bir Claude Code oturumunun icinde (bunlar slash komutlari, shell komutu degil):
```text
/plugin marketplace add boraeresici/security-audit-kit#stable
/plugin install security-audit-kit@security-audit-kit
```
ya da terminalden:
```bash
claude plugin marketplace add boraeresici/security-audit-kit#stable
claude plugin install security-audit-kit@security-audit-kit
```
`boraeresici/security-audit-kit` yerine yerel bir klon da kullanilabilir. Mutlak yolunu ya da `./`
ile baslayan goreli bir yol ver. Dosyalari oldugu yerden yukler, degisiklikler bir sonraki
oturumda gorunur. Plugin v1.21.0'dan itibaren surumlerde var. Geri almak icin: `claude plugin uninstall security-audit-kit@security-audit-kit`,
ardindan `claude plugin marketplace remove security-audit-kit`.

Bir oturum plugin'leri basladiginda yukler. Terminalden kurduktan sonra **yeni** bir konusma ac.
VS Code eklentisinde once Komut Paleti'nden (`Cmd/Ctrl+Shift+P`) **Developer: Reload Window**'u
calistir, sonra bes skill'i gormek icin `/security-audit-kit:` yaz.

- **Kanallar:** `#stable` yalnizca surumleri izler: her surum etiketine ilerler, yayimlanmamis ise
  asla. `#v1.31.0` tek bir surumu dondurur (guncelleme yok). Ref vermezsen `main`'i, yani gelistirme
  hattini alirsin. Guncellemeler, `/plugin` → Marketplaces'ta bu marketplace icin otomatik guncellemeyi
  acmadikca elle yapilir (`/plugin` → Installed → Update). Bkz. [updates](docs/install.md#updates) (Ingilizce).
- **Tarayiciyi skill'lerin ikinci bir kopyasi olmadan vendor'la:** `bash bootstrap.sh <tag> --no-skills`
  (kitin zaten kurulu oldugu bir repoda: `bash tools/security-audit-kit/install.sh --no-skills`).
  Bu, hook'lari ve config'i baglar ve onceki bir kurulumun biraktigi skill kopyalarini kaldirir;
  ama yalnizca kesin olarak kitin olanlari: kurulumda kaydedilmis ya da bu surumun veya yayimlanmis
  herhangi bir surumun sablonuyla birebir ayni olanlari. Senin duzenledigin bir kopya kalir ve
  nasil kaldirilacagi yazilir. Secim hatirlanir, sonraki yukseltmeler ona uyar; `--with-skills`
  skill'leri yeniden kopyalar.
- **Skill adlari:** plugin skill'leri ad alaniyla gelir: `/security-audit-kit:sec-triage`,
  `/security-audit-kit:sec-audit` ve digerleri.
- **Codex:** ayni plugin Codex'e `codex plugin marketplace add` ve `codex plugin add` ile kurulur;
  bkz. [the skills in Codex](docs/install.md#the-skills-in-codex) (Ingilizce).
- **GitHub Copilot ve Cursor:** plugin klasorunde bir Agent Plugins 1.0 manifesti de var
  (`plugin/plugin.json`); VS Code, Copilot CLI ve Cursor onu okur. Bkz.
  [the skills in GitHub Copilot and Cursor](docs/install.md#the-skills-in-github-copilot-and-cursor) (Ingilizce).
  VS Code'da (`chat.plugins.enabled` acikken): [![Install in VS Code](https://img.shields.io/badge/VS_Code-Install_plugin-0098FF?logo=visualstudiocode&logoColor=white)](https://vscode.dev/redirect?url=vscode%3A%2F%2Fchat-plugin%2Finstall%3Fsource%3Dboraeresici%252Fsecurity-audit-kit%2523stable%26plugin%3Dsecurity-audit-kit)
- **Plugin'in asla yapmadiklari:** tarayiciyi indirmez, hook'lara ya da `.security-audit.conf`'a
  dokunmaz, `scan.sh`'in kendi kopyasini calistirmaz. Vendor'lanmis tarayici bulamayan bir skill
  bunu soyler ve nasil eklenecegini anlatir.
- **Vendor'lanmis tarayiciyi hicbir skill guncellemez.** Her rapor pin'lenmis surumu yazar.
  Daha yeni bir surum olup olmadigini `bootstrap.sh --check` soyler; onu siz calistirirsiniz ya da
  hook'lar gosterir, skill'ler calistirmaz. Pin ekibin kararidir; hook'lari ve CI'lari ayni surumu
  calistirir.

**Duzenleme kontrolu (istege bagli, `install.sh --with-edit-hook`).** Ajan her Edit ya da Write yaptiginda, repodaki
vendor edilmis tarayiciyi yalnizca o dosyada calistirir (`scan.sh edit`, semgrep) ve yeni bulgulari
ajanin baglamina ekler. Asla engellemez, tarama kaydi yazmaz. Temiz bir dosya hicbir sey eklemez.
Kontrol edemedigi bir dosya (uvx yok, sure butcesi asildi, tarayici hatasi, vendor edilmis kit yok)
**kontrol edilmedi** diye soylenir, asla temiz denmez. Yalnizca semgrep kural paketlerinin bildigini
bulur: kurali olmayan bir kalip (ornegin topluluk paketlerinin isaretlemedigi `os.system(input())`)
sessizce gecer; sessiz bir duzenleme kontrolu bir inceleme yerine gecmez. Her bulgu ve her sebep oturumda bir kez
soylenir. Hook, git hook'lari gibi senin yetkilerinle calisir; okunabilir bir script'tir:
[`hooks/post-edit-check.sh`](hooks/post-edit-check.sh) ve `.claude/settings.local.json`'a baglanir; kitin
butunluk kontrolunden sonra `.git` icindeki kopyasindan calisir
(1.22.0'da plugin'in icindeydi; plugin dizini hook'u yalnizca Verified kuruluslardan kabul ettigi icin
1.22.1'den beri plugin yalnizca skill'lerden olusur). Kapatmak icin `.security-audit.conf`'a
`EDIT_CHECK=0`. Kitin git hook'lari yine `install.sh`'ten gelir; kurulum oncesi agent hook'u istege
baglidir (`--with-agent-hook`). Plugin kanali yeni: bu
surum itibariyla herkese acik listelenmeden once kendi projelerin icin.

## Diger kurulum yollari

Ikisi de kiti hedef repoda `tools/security-audit-kit/` altina koyar, sonra repo
kokunden `install.sh` kosulur (hook'lar bu path'i hardcode eder).

**Klonla, sonra kopyala** — air-gapped, ya da once tum repo'yu incelemek istersen:
```bash
git clone https://github.com/boraeresici/security-audit-kit.git
mkdir -p /hedef/proje/tools
cp -R security-audit-kit /hedef/proje/tools/security-audit-kit
cd /hedef/proje && bash tools/security-audit-kit/install.sh
```

**Zaten kuran bir projeden kopyala** — offline, ag yok; ayni vendor kopyayi baska bir
yerel repoya yatay tasi:
```bash
cp -R /proje-a/tools/security-audit-kit /proje-b/tools/
cd /proje-b && bash tools/security-audit-kit/install.sh
```

## Kurulumdan sonra: skill'leri Claude Code'da gorunur yapmak

Bes `sec-*` skill'i duz dosyalardir: `<repo-koku>/.claude/skills/<ad>/SKILL.md`. Claude Code
bunlari diskten okur, yani **senin gormen icin commit gerekmez**. Gorunup gorunmemesini iki
sey belirler:

1. **Claude Code'un calisma koku, `.claude/skills`'i tutan repo koku OLMALI.** Sadece
   `<kok>/.claude/skills` taranir — alt klasorler taranmaz, `--add-dir` de taramayi
   genisletmez. Birden fazla repo'yu yan yana bir kapsayici klasorde tutuyorsan ve
   editorde **kapsayiciyi** acarsan, repolardan birine kurulan skill'ler yuklenmez:

   ```
   work/acme/                 <- editorde BUNU acmak: skill yok
     backend/                 <- BUNU acmak: skill'ler yuklenir
       tools/security-audit-kit/
       .claude/skills/sec-*/
     frontend/                <- kendi kurulumunu ister
   ```

2. **Yeni bir oturum baslat.** Skill'ler oturum basinda taranir; oturum ortasinda
   `/skills` icinden ac/kapa yapmak yeni kurulanlari kesfetmez.

`/skills` ile dogrula — `sec-audit`, `sec-triage`, `sec-sast-deep`, `sec-ai-review` ve
`sec-threat-model` listede olmali.

**Commit senin icin degil, takim arkadaslarin icin.** Skill'ler ekibin geri kalanina
diger her dosya gibi git uzerinden ulasir:

```bash
git add .claude/skills tools/security-audit-kit .security-audit.conf .security-exclusions.md
git commit -m "chore(sec): security-audit-kit ekle"
```

**Repo basina bir kurulum.** Kit tasarim geregi repo kapsamlidir: hook'lar o repo'nun
`core.hooksPath`'i uzerinden baglanir, `.security-audit.conf` o repo'nun SAST yollarini
tasir, bulgular o repo'nun `docs/security/scan-findings/` klasorune duser. Iki ayri repodaki
backend ile frontend iki ayri kurulum ister — repolar arasi bir mod yoktur.

## pre-commit framework ile (kitin kendi hook'larina alternatif)

Zaten [pre-commit](https://pre-commit.com) kullaniyorsan, kitin git hook'lari yerine onu
`.pre-commit-config.yaml`'ine ekle:

```yaml
- repo: https://github.com/boraeresici/security-audit-kit
  rev: v1.31.0          # bir tag'e pinle
  hooks:
    - id: sec-staged   # her commit: staged-secret taramasi
    - id: sec-deps     # bagimlilik manifesti degisince: CVE audit
    - id: sec-all      # pre-push / manual: tam tarama
```
```bash
pre-commit install                         # sec-staged + sec-deps
pre-commit install --hook-type pre-push    # sec-all
```

`install.sh` repoda zaten olan hook'lari **korur**: `.git/hooks`, `.husky` gibi ozel bir
`core.hooksPath`, pre-commit framework. Bulduklarini adlariyla yazar ve zincirler: `core.hooksPath`,
`.git/security-audit-hooks/` icinde uretilen sarmalayicilari gosterir; bunlar once kitin hook'unu,
sonra repo'nun kendi hook'unu ayni argumanlar ve stdin ile calistirir. Senin hook'un basarisiz
olursa commit yine bloklanir. Hic hook'u olmayan repo da soru sormadan ayni sarmalayicilari alir:
hook'lar asla vendor edilmis agactan calismaz (checkout edilen bir branch oraya hook ekleyebilir ya da
birini degistirebilir). Her sarmalayici once kiti kurulumda kaydedilen manifest'e karsi kontrol eder,
farkliysa calistirmaz; incelenmis bir kit guncellemesinden sonra kabul etmek icin `install.sh`'i
yeniden kostur (bootstrap bunu yapar).

**Worktree'ler** tek bir git config'i paylasir, yani bir `core.hooksPath` hepsine gecerlidir. Var
olmayan bir dizini gosteren hooksPath, git'in **hicbir hook'u sessizce calistirmamasina** yol acar:
ne kitinkileri ne de seninkileri. Bu, bir worktree'nin branch'inde kit olmadiginda ya da yol kiti
kaldirmis bir worktree'ye gittiginde olur. Bu yuzden birden fazla worktree varsa install ortak git
dizinindeki sarmalayicilari kullanir. Kitin olmadigi worktree her commit/push'ta kitin kontrolunun
calismadigini soyler. `scan.sh doctor` ve her taramanin kapanis ozeti hicbir yeri gostermeyen bir
hooksPath'i adiyla soyler. Kurulumun degistirdikleri `.git/security-audit-install.state` dosyasina yazilir ve
**`install.sh --uninstall`** tam olarak bunlari geri alir:
- `core.hooksPath` eski degerine doner (ya da kaldirilir);
- sarmalayicilar silinir;
- duzenlemedigin skill'ler silinir;
- agent hook kaydi, kurulum eklediyse kaldirilir.

`.security-audit.conf`, `.security-exclusions.md`, tarama kaydi, duzenledigin skill'ler ve vendor'daki
kit korunur. `--uninstall`'i iki kez calistirmak guvenlidir.

**Ya** pre-commit framework **ya da** kitin kendi hook'lari (`install.sh` / `core.hooksPath`)
kullan, ikisi birden degil (`core.hooksPath` pre-commit'i golgeler). Hook'lara dokunmadan
yalniz Claude skill'leri + config icin: `bash tools/security-audit-kit/install.sh --skills-only`.

Neden bu bicim (kitin kendi felsefesiyle tutarli):
- **`curl | bash` YOK.** Bu bir *guvenlik* aracidir — indir, gozden gecir, sonra
  calistir. Uzaktan scripti dogrudan shell'e pipe etmek tam da kitin uyardigi
  anti-pattern'dir.
- **Pinleme pratikte zorunlu.** Hareketli ref (`main`) "CI ile drift yok" vaadini
  bozar; tag/SHA vermezsen bootstrap uyarir. `.kit-version` (ref + cozulen SHA)
  yazar — commit'lersen tum takim tek pinli surumu paylasir. `--expect=<sha>` ile pini
  **dayatabilirsin** (ref baska commit'e cozulurse reddeder); ayrica pinli bir ref'i
  yeniden vendor'larken farkli commit'e tasinmissa (tag-repoint korumasi) `--allow-ref-change`
  vermeden reddedilir.
- **Auto-scan opt-in** (`--scan`), varsayilan DEGIL — kitin **kapi (hook,
  deterministik) ↔ yargi (`/sec-triage`, Claude gerekir)** ayrimina saygi.
- **Idempotent.** Yeni pinli surume gecmek icin
  `bash tools/security-audit-kit/bootstrap.sh <yeni-tag>` (vendor kopyayi ust-yazar,
  `.security-audit.conf`'unu korur).

**Upstream guncelleme isteyen takimlar icin alternatif:** kiti bootstrap-kopya
yerine git `submodule`/`subtree` olarak vendor'la. Daha agir (submodule surtunmesi);
yalniz kit repo'sundan `git`-takipli guncelleme istiyorsan deger.

### Guncellemeyi fark etme + uygulama

Bootstrap **kopya (vendor)** yapar — projenin `git`'i kit repo'sunu takip etmez,
yani "upstream degisti" demez. Iki yolla ogrenirsin:

1. **`--check` (yerlesik, salt-okunur).** Vendor'daki `.kit-version`'i kit
   repo'sundaki en son **stabil** release tag'i ile `git ls-remote` uzerinden karsilastirir. Release
   candidate'ler yalniz rc kanalinda onerilir; bu kanali `--check --channel=rc` ya da `KIT_CHANNEL=rc`
   ile acikca secersin. Stabil kanalda daha yeni bir RC varsa adi gecer ama onerilmez. Ardindan aradaki her surumun **upgrade notes**'unu yazar;
   bunlari o tag'in CHANGELOG'undan tek commit'lik shallow fetch ile okur. Vendor'daki kopyana
   dokunmaz:
   ```bash
   bash tools/security-audit-kit/bootstrap.sh --check
   # vendored version : v1.19.1
   # latest tag       : v1.31.0
   # !! UPDATE AVAILABLE -> bash tools/security-audit-kit/bootstrap.sh v1.31.0
   # upgrade notes v1.19.1 -> v1.31.0 (do these when you update):
   #   [1.20.0]
   #     Read the first three before updating: they change what scripts that read the kit's output see.
   #     - **`summary.json` schema 2 (breaking for parsers of `status`).** The value "fail" is gone: ...
   ```
   Cikis kodu: `0` = guncel, `1` = guncelleme var, `2` = belirlenemedi (kit repo'suna erisilemedi,
   release tag'i yok) — periyodik kontrol veya bir `make` hedefine baglanabilir. Her surum bir *Upgrade notes* bolumu tasir (release script'i
   bolum yoksa tag kesmez); "yapacak bir sey yok" boylece ima edilmez, yazilir. Guncellemeden sonra
   `install.sh`'i tekrar calistirmak `.security-audit.conf`'unu korur ve yeni ornekte olup senin
   config'inde olmayan ayarlari adlariyla soyler.
2. **Kit repo'sunun release'lerini izle** (GitHub Watch → Custom → Releases): yeni
   tag cikinca bildirim alirsin.

**Guncellemeyi uygula** (idempotent — vendor kopyayi ust-yazar,
`.security-audit.conf`'unu korur):
```bash
bash tools/security-audit-kit/bootstrap.sh v1.31.0   # yeni pinli tag
git diff -- tools/security-audit-kit                 # ne degisti, gozden gecir
git add tools/security-audit-kit && git commit -m "chore(sec): security-audit-kit v1.31.0'e yukselt"
```
Commit'lenen `.kit-version` (ref + SHA + icerik ozeti) takimin hangi pinli surumu kullandiginin
ortak kaydidir ve `--check`'in bir sonraki sefer karsilastiracagi referanstir. Ucuncu alan pini
DOSYALARA baglar: `scan.sh verify` bunu yeniden hesaplar ve **pin, vendor'daki dosyalarin ait
olmadigi bir surumu iddia ediyorsa hata verir** — git tarafindan izlenmeyen bir `.kit-version`,
vendor agacini eski bir surume geri alan bir checkout'tan sag cikarsa takim kullanmadigi bir
surumu kullandigini sanir. Eski bootstrap ile yazilmis pinlerde ozet yoktur; verify bu durumda
tag'i vendor'daki `CHANGELOG` ile karsilastirir. Uyusmazlikta `bootstrap.sh <tag> --expect=<sha>`
ile yeniden vendor et.

### Bagimlilik CVE'leri icin erisilebilirlik (opt-in)

`OSV_CALL_ANALYSIS=go bash scan.sh osv`, osv-scanner'a zafiyetli sembolun kodunda gercekten
**cagrilip cagrilmadigini** sordurur. Acmayi guvenli kilan iki kural:

- **Kapi gevsemez.** Call analysis acikken osv-scanner cagrilmayan zafiyetleri varsayilan olarak
  duser; kit her zaman `--all-vulns` ile birlikte gecirir, boylece bulgu kumesi ve exit kodu
  degismez. Kazandigin sey triyaj icin bir *cagrildi / cagrilmadi* sinyalidir — daha az bulgu degil.
- **Build script yok.** Rust call analysis, bagimlilik agacinin build scriptlerini calistirarak
  calisir. Ne raporlayacagina karar vermek icin guvenilmeyen kod calistiran bir tarayici kendi
  kalemize goldur; bu yuzden `OSV_ALLOW_BUILD_SCRIPTS=1` ile acikca kabul etmedikce **reddedilir**.

osv-scanner'in hicbir sey calistirmadan destekledigi ekosistem Go'dur. Python ve JS icin
erisilebilirlik daha agir bir arac (`dep-scan`) ister ve shipping edilmiyor — ayrica "cagrilmadi"
isareti kanit da degildir: cagri grafikleri reflection'i, dinamik dispatch'i ve plugin yuklemeyi
kacirir, bu yuzden `sec-triage` bunu bir hukum degil, teraziye basan agir bir parmak sayar.

## Platform notlari (Windows: WSL2 kullan)

Kit bash-oncelikli. Linux ve macOS native; Windows'ta desteklenen yol **WSL2**.

| Ortam | Durum | Not |
|---|---|---|
| Linux | ✓ tam | native |
| macOS | ✓ tam | native (bash 3.2 — scriptler bilerek POSIX'e yakin durur) |
| **WSL2** | ✓ tam | her seyi WSL dosya sistemi *icinde* kos; docker boyutlari Docker Desktop WSL entegrasyonuyla calisir |
| Git Bash / MSYS | Kismi | `uvx`/`pipx` boyutlari ve git hook'lari calisir; **docker** boyutlari (secret, container, sbom, osv) guvenilmez — MSYS `/repo` mount'unu docker gormeden once Windows yoluna cevirir. Basina `MSYS_NO_PATHCONV=1` koy ya da WSL2'ye gec |
| PowerShell / cmd | ✗ | desteklenmiyor — bash yok |

`scan.sh doctor` hangisinde kostugunu yazar; boylece bozulmus bir mount debug edilmek yerine adiyla
soylenir. WSL2'de onemli iki aliskanlik:

- **Repo'yu Linux tarafinda tut** (`~/code/...`, `/mnt/c/...` degil). `/mnt/c` koprusu uzerinden
  tarama davranisi degistirecek kadar yavastir — buyuk bir gecmiste gitleaks saniyelerden dakikalara
  cikar.
- **Docker Desktop'in WSL entegrasyonunu ac**; yoksa WSL icinde `docker info` basarisiz olur ve kit o
  boyutlari bildirimle atlar (eksik-toolchain sozlesmesi calisiyor demektir — ama sandigindan az
  tarama yapiyor olursun).

> **Bizim tarafimizdan gercek bir WSL2 makinesinde henuz dogrulanmadi.** Yukaridaki yol scriptlerin
> calisma biciminden cikiyor ve `doctor` neyi tespit ettigini soyluyor; WSL2 ya da Git Bash'te
> kosarsan sonucu bildirmen degerli olur.

## Gereksinimler (hangisi yoksa o boyut atlanir)
- **docker** — gitleaks / trivy / syft / osv-scanner (pinli image, kurulum yok)
- **uvx veya pipx** — semgrep / checkov / pip-audit / guarddog / zizmor (kurulum yok, on-demand)
- **pnpm / yarn / npm** — JS dep audit (projede hangisi varsa)
- **python3** *(opsiyonel)* — `evidence.json`, `kit.sarif` ve HTML rapor; yalniz stdlib, kurulacak
  paket yok. Yoksa tarama aynen calisir, sadece bu ciktilar uretilmez.

Hicbir tool'u kalici kurmana gerek yok. Her surum pinli — Python araclari
(semgrep/checkov/pip-audit) surumle, docker araclari (gitleaks/trivy/syft) **immutable
digest**'le — yani CI ile drift yok. Pinleri gormek icin: `scan.sh doctor`.

**trivy'nin zafiyet DB'si bir kez indirilir ve tekrar kullanilir.** Repoda degil, bir docker
volume'unda durur (`security-audit-trivy`; ~130 MiB indirme, acildiginda diskte ~1,7 GB).
`TRIVY_DB_MAX_AGE_H`'den (varsayilan 24: upstream DB'yi gunde bir yeniden uretir) eskiyse yenilenir.
Bu repoda olculdu: `scan.sh all` 46–58 sn'den 6,5–9,6 sn'ye, container taramasi 39–49 sn'den ~2 sn'ye
indi; bulgular ayni. Ilk kosu DB'yi indirir ve bunu soyler; `scan.sh warm` bunu ve pinli image'larin
cekilmesini onceden yapar, boylece ilk pre-push beklemez. `SCAN_OFFLINE=1` hic indirmez: cache'teki
DB'yi yasi ne olursa olsun kullanir, hic yoksa container boyutu `skipped` olur (pass degil). CI icin
`TRIVY_CACHE`'i mutlak bir yola ayarla ve o dizini cache'le. `scan.sh doctor` cache'teki DB'yi ve
yasini gosterir. `summary.json` DB'nin `updated_at`'ini `provenance`'a (dolayisiyla `evidence.json`'a),
yasini `trivy_db`'ye yazar. Yeri geri almak icin: `docker volume rm security-audit-trivy`.

## Kullanim

```
bash tools/security-audit-kit/scan.sh all        # tam (PR oncesi)
bash tools/security-audit-kit/scan.sh fast       # staged-secret + deps (paket-yukleme)
bash tools/security-audit-kit/scan.sh staged     # staged degisikliklerde saniye-alti sir taramasi
bash tools/security-audit-kit/scan.sh changed    # sadece degisen dosyalarda SAST (diff-aware, hizli)
bash tools/security-audit-kit/scan.sh secret|sast|deps|iac|container|sbom
bash tools/security-audit-kit/scan.sh osv        # opsiyonel: cok-ekosistem dep CVE (OSV-Scanner)
bash tools/security-audit-kit/scan.sh guarddog   # opsiyonel: kotu niyetli/typosquat dep (GuardDog; network gerekir)
bash tools/security-audit-kit/scan.sh zizmor     # opsiyonel: GitHub Actions guvenligi (zizmor; offline)
bash tools/security-audit-kit/scan.sh pkgcheck npm lodash    # opsiyonel: TEK paketi kurulmadan ONCE kontrol et
bash tools/security-audit-kit/scan.sh doctor     # toolchain, pinler, tespit edilen projeler
bash tools/security-audit-kit/scan.sh verify     # kit dosyalarini CHECKSUMS'a karsi dogrula (butunluk)
bash tools/security-audit-kit/scan.sh evidence   # diskteki SARIF'ten evidence.json'i yeniden uret
bash tools/security-audit-kit/scan.sh report     # tek dosyalik HTML raporu uret
bash tools/security-audit-kit/scan.sh decide     # bir bulgu hakkinda kisinin kararini kaydet
bash tools/security-audit-kit/scan.sh ui         # kaydin salt okunur yerel gorunumu (127.0.0.1, tek kullanimlik link)
bash tools/security-audit-kit/scan.sh help       # komutlar, gate etiketleri, onkosullar, `all`'un disinda kalanlar
```

**Ilk kosu:** `scan.sh doctor` → `scan.sh all` → kapanis ozetini oku → `/sec-triage`. Her tarama
tek ekranlik bir kapanis ozetiyle biter: her boyutun durumu, suresi ve nedeni; komutun kapsamadigi
boyutlar. Docker ya da uvx/pipx eksikse hangi boyutlarin denetlenmedigini ve nasil duzeltilecegini
tek satirda yazar. Bu satir her hook kosusunda tekrarlanir, cunku kurulum gunu ile push gunu ayni
gun degildir. Bir sey bloklarsa ozet bunun bir bulgu mu (bloku kaldirma yollariyla) yoksa coken bir
tarayici mi (taramayi duzelt, asla allowlist'e ekleme) oldugunu soyler.

Tarama checkout edilmis kodu okur. Branch upstream'inin gerisindeyse remote'takinden eski kodu
degerlendirmis olur: upstream'de duzeltilmis bulgular acik gorunur, upstream'e eklenen kod hic
taranmamistir. Kapanis ozeti bunu yazar:
`── git: main is 12 commit(s) behind origin/main (as of the last fetch, 3h ago) — this scan saw older code …`;
`doctor` da taramadan once soyler. Bu bir uyaridir, asla blok degil. Kit fetch yapmaz; "geride"
son fetch'e goredir ve satir o fetch'in yasini da verir.

`scan.sh changed`, remote'un varsayilan branch'iyle merge-base'den bu yana degisen dosyalari tarar
(`origin/HEAD`, yoksa `origin/main`, yoksa `origin/master`). `BASE_REF=<ref>` tabani elle verir.
Ikisi de yoksa yalniz commit edilmemis degisikliklere bakar. Kosu her durumda tabanini yazar
(`vs origin/master`).

Her kosu makine-okunur bir `docs/security/scan-findings/summary.json` yazar: gate'in karari
(`gate.exit_code`, `gate.blocked_by`), onu yazan kosunun `run_id`'si (asagidaki *Ayni anda iki
tarama* bolumune bak) ve boyut basina gercekte ne oldugu — `pass`, `findings`, `error`, `skipped`,
`indeterminate` ya da `not_applicable`, nedeniyle birlikte. Araci eksik olan ya da coken bir boyut
`skipped`/`error` olur, asla `pass` degil. Neyin, neyle tarandigini da kaydeder (`provenance`:
commit, kirli calisma agaci, kit surumu, config, kurallar, arac pinleri, kapsam) ve bu kosunun
hangi SARIF dosyalarini urettigini (`artifacts`, sha256 ile). Sozlesme ve eski `pass`/`fail`
bicimden gecis: [docs/schema/summary.md](docs/schema/summary.md). `SARIF=1` ile arac-basina SARIF de uretilir (GitHub code scanning / IDE icin)
-> `.../sarif/` (her `SARIF=1` kosusunda yenilenir: yalniz o kosunun dosyalarini tutar, onceki
bir kosununkini asla) ; yani sira **`evidence.json`** — yalniz bu kosunun listeledigi SARIF
dosyalarindan ve gercekten bir sey denetlemis boyutlardan uretilir: her boyuttan her bulgu **tek bir bicimde**,
severity `critical|high|medium|low|info` olarak normalize edilmis ve aracin kendi degeri yaninda
aynen korunmus halde. Var olma sebebi araclarin uyusmamasi: osv-scanner CVSS 9.1'lik bir advisory'ye
`warning` der, semgrep `ERROR` der, gitleaks'te severity hic yoktur — ham ciktida "ciddiyete gore
sirala" bu yuzden mumkun degildir. Alanlar, arac-basina esleme tablolari ve garantiler
(deterministik + diff'lenebilir, mukerrer temizligi, repo-goreli path, asla skor uydurmaz)
[docs/schema/evidence.md](docs/schema/evidence.md) icinde tanimli. `python3` gerekir; yoksa adim
atlanir, hata verilmez.

Bir yargi pasi `findings-<tarih>.md` yazdiktan sonra ayni adim bu kararlari da icine katar ve
**`sarif/kit.sarif`** uretir — skill'lerin kendi bulgulari (cagri yolu izlenerek bulunmus bir IDOR,
bir prompt-injection sink'i) SARIF 2.1.0 olarak, yani herhangi bir tarayici alarmi gibi GitHub Code
Scanning'e ulasir. Tarayici bulgulari tekrar raporlanmaz (kendi SARIF'leri zaten var); bastirilmis
bulgular ise kaybolmaz, triyaj gerekcesiyle **bastirilmis olarak** yazilir. Mevcut self-audit
workflow'u `sarif/` dizininin tamamini yukledigi icin ek bir baglanti gerekmez.

Insan icin ise `REPORT=html` (ya da `scan.sh report`) ayni kaydi **tek basina yeterli bir
`report-<tarih>.html`** olarak render eder — server yok, JS yok, disariya istek yok; offline
acilir ve dogrudan PDF'e basilir. SARIF'in gosteremedigini gosterir: her tarayici bulgusunun
triyaj karari ve kayit altindaki bastirilmis bulgular. Basligi yalniz kefil olabildigini soyler:
*clean* ancak uygulanan her boyut gercekten bir sey denetlediyse ve raporlanan bulgu yoksa yazilir.
Aksi halde *NOT complete* (atlanan ya da coken boyutun adiyla), *blocked* (her engelleyen adiyla;
coken arac "scan error, not a finding" olarak) ya da *unknown* der. Tarama zamani ile rapor tarihi
ayri gosterilir. `scan.sh report` / `scan.sh evidence` dosyalarini uretemezlerse 1 ile cikar;
taramanin sonundaki rapor hatasi ekrana yazilir ama taramanin cikis kodunu degistirmez.

Otomatik tetik (install sonrasi):
- **pre-commit** — her zaman saniye-alti staged-secret taramasi (`scan.sh staged`); ayrica
  bagimlilik manifesti stage edilirse `scan.sh deps` (ikisi de HARD). **Merge sirasinda** karsi
  branch'in tamami stage edilir. O branch'te zaten olan bir satirdaki secret *raporlanir*: zaten
  upstream'de oldugu icin triyaji orada yapilir ve bloklamaz. Yalnizca merge'un kendisinin
  ekledigi bir satirdaki secret (bir cakisma cozumu, merge sirasinda yapilan bir duzenleme)
  bloklar.
- **pre-push** — once `scan.sh verify` (butunluk, saniye-alti), sonra `scan.sh all` (ikisi de HARD).
  PR'dan hemen once. Verify once kosar: bir taramanin exit kodu, ancak onu ureten kit pinledigin
  kit ise anlamlidir.
- Bypass (acil): `SKIP_SECURITY=1 git commit` / `git push --no-verify`.

**Ayni anda iki tarama.** Pre-push `all` kosarken senin elle `scan.sh sast` kosman siradan bir
durum; ikisi de ayni `raw-<tarih>.log` dosyasina yaziyordu (satirlar birbirine giriyordu) ve ayni
`summary.json`'i — ki `/sec-triage` onu yarim halde okuyabiliyordu. Artik `.git/security-audit-cache/`
altinda `mkdir` tabanli bir kilit *yazicilari* siraya sokuyor: `summary.json` once gecici dosyaya
yazilip rename ediliyor (okuyan ya eski ya yeni kaydi gorur, asla yarisini degil) ve ikinci kosu
kilit icin `SCAN_LOCK_WAIT` saniye (varsayilan 30) bekliyor. Alamazsa **tarama yine de kosar** —
baskasi tarama yapiyor diye bir push asla bloklanmaz — sadece kendi kaydina yazar ve bunu soyler.
Kilit yalniz sahibi gercekten yoksa geri alinir, asla sadece yasi yuzunden degil (uzun bir tarama
korunur): sahibin PID'i olu ise, canli ama baska bir surec ise (PID yeniden kullanimi; baslangic
zamanindan anlasilir) ya da kilit baska bir host'ta alinmis ve heartbeat'i (her
`SCAN_LOCK_HEARTBEAT_SEC`, 30 saniyede yenilenir) `SCAN_LOCK_STALE_MIN` (60) dakikadir susmus ise.
Okunamayan bir kilit beklenmez, birkac saniye sonra geri alinir. Ayni bayat kilidi birden fazla kosu
gorurse yalniz biri geri alir. Bir kosu kilidi yalniz kendi token'i hala gecerliyken siler ve
yalniz o token'la yayinlar. Kilidi elinden alinan kosu kaydini `runs/<run-id>/` altinda tutar.
`scan.sh doctor` kilidin bos/tutulu (kim tarafindan)/bayat (neden) oldugunu yazar.

Her kosu bir kimlik alir (`summary.json` icinde `run_id`) ve kaydini once kendi
`scan-findings/runs/<run-id>/` dizininde kurar. Ortak kayda (`summary.json`, `sarif/`,
`evidence.json`, `report-<tarih>.html`) yalniz kilit sahibi, en sonda, Ctrl-C'nin bolemeyecegi kisa
bir adimla yayinlar; `summary.json` en son gider. Kilidi alamayan kosu ortak kayda hic dokunmaz;
kendi tam kaydini (ham log, ozet, SARIF, evidence) `SCAN_RUNS_KEEP_DAYS` (7) gun boyunca
`runs/<run-id>/` altinda tutar. Iptal edilen kosu durur, hicbir sey yayinlamaz ve onceki kaydi
oldugu gibi birakir. `scan.sh evidence` / `report` ortak kaydi yeniden yazdigi icin kilit yoksa
yazmak yerine reddeder (cikis 1).

> **Vendor'daki kit salt-okunurdur.** `tools/security-audit-kit/` elle duzenlenmez — ne sen, ne bir
> takim arkadasin, ne de triyaj sirasinda tarayiciyi "duzelten" bir AI asistani. Duzenleme bir
> sonraki `bootstrap.sh` ile kaybolur, o ana kadar da pre-push herkesi bloklar. Gercek bir bug mi
> buldun? Upstream'e bildir ve pini bump et. Kitin kendi skill'leri bunu sert kural olarak tasir.

## Kurulum ani penceresi — `scan.sh pkgcheck` ve ajan hook'u

Diger butun bagimlilik boyutlari **zaten repoda olan** bir manifest'i okur. Kotu niyetli bir paket
icin bu bir adim gec kalmaktir: `npm i <pkg>` ve `pip install <pkg>`, paketi cozer cozmez kurulum
script'ini calistirir; kitin pre-commit hook'u degisen manifest'i ancak bundan **sonra** gorur. Bir
git hook'u kurulumu goremez, ama bir ajan tool-call hook'u gorebilir.

```bash
bash tools/security-audit-kit/scan.sh pkgcheck npm lodash react@18.2.0   # ad-hoc, istedigin zaman
bash tools/security-audit-kit/install.sh --with-agent-hook               # opt-in: ajana bagla
```

`--with-agent-hook`, `.claude/settings.local.json` icine `Bash` araci icin bir `PreToolUse` hook'u ekler
(idempotent; baska hicbir seyi yeniden yazmaz). Hook `.git/security-audit-agent/` icindeki kopyadan,
kitin butunluk kontrolunden sonra calisir; `install.sh` terminalde bir kez sorar
([docs/usage.md](docs/usage.md#where-the-agent-hooks-live)). Ajan kurulum komutunu calistirmadan once hook, o komut
satirindaki paket adlarini alip guarddog'a sorar — henuz hicbir sey calismamisken. Isaretlenen paket
tool cagrisini bloklar; ajana neyin atesledigi ve tekrar denememesi gerektigi soylenir.

**Neyi bloklar, ve liste neden kisa.** guarddog tek bir sayi altinda iki farkli sey raporlar:
`capability-*` kurallari (paketin ne YAPABILECEGI — `requests` uc tane atesliyor) ve `threat-*`/metadata
kurallari (neyin yanlis gorundugu). Ikisi de dogrudan "blokla"ya karsilik gelmiyor. 2026-08-24'te en cok
kurulan 18 pypi/npm paketi uzerinde olculdu: **15 farkli capability-disi kural, 8 pakette atesledi** —
pandas ve setuptools'ta `threat-process-download-exec`, typescript'te `metadata_mismatch` dahil.
`pip install django`'yu reddeden bir kapi kaldirilir, kaldirilan kapi da kimseyi korumaz. Bu yuzden kit
yalnizca ~24 kotu-niyet-spesifik kuralda bloklar (typosquatting, dependency confusion, kurulum aninda
network, reverse shell, exfiltration, cryptomining, keylogging, maintainer domain devralma) — ve
bunlarin hicbiri o 18 pakette **atesle(me)di**. Geri kalan her sey not olarak yazilir ve gecirilir.
`.security-audit.conf` icinde `PKGCHECK_BLOCK_EXTRA` / `PKGCHECK_REPORT_EXTRA` ile ayarlanir.

**Ne YAPMADIGI, acikca:**
- **Ajanin** tool cagrilarini korur. Terminale elle `npm i` yazan bir insani kapsamaz — hicbir hook
  bunu goremez.
- Inceleyemedigi her sey **gecirilir, ama yuksek sesle**: network yoksa, `uvx`/`pipx` yoksa, VCS/yerel
  yol kurulumuysa, paket registry'de 404 ise. guarddog indirme basarisiz oldugunda bile *"No risks
  found"* yazar; kit bu yuzden basarisiz indirmeyi `INDETERMINATE` sayar — asla "temiz" degil.
- Bu bir CVE kontrolu degildir. `pkgcheck` "bu paket kotu niyetli mi?" diye sorar; `deps`/`osv` ise
  "bilinen zafiyeti var mi?" diye. Ikisi birlikte, ya da hicbiri.
- Bir paketin ilk kontrolu ~15-20 sn (guarddog indirip analiz eder). Guarddog'un *buldugu*
  `.git/security-audit-cache/` altinda saklanir; anahtar paket, surum **ve pinlenmis guarddog
  surumu**dur. Sonraki her kontrol bu bulgulari o anki politikayla yeniden yargilar: `PKGCHECK_BLOCK_EXTRA`'ya
  bir kural eklemek, dun izin verilmis bir paketi yeniden indirmeden bloklar. Tam `pkg@version` kaydi
  hic eskimez, surumsuz olan bir gun sonra eskir. `PKGCHECK_CACHE=refresh` yeniden tarar ve kaydi
  degistirir, `PKGCHECK_CACHE=off` cache'i atlar. Yarim yazilmis bir kayit cache'te yok sayilir;
  INDETERMINATE sonuc hic saklanmaz. `scan.sh doctor`
  hook'un bagli olup olmadigini, cache'in yerini ve kac kuralin blokladigini yazar.

## Kendi kurallarin — `semgrep-rules/` + bir `.gitleaks.toml` girdisi

Kit registry paketlerini kosar; bunlar **senin** degismezlerini bilmez: her ORM sorgusu tenant ile
sinirli olmali, su alan tipi yasak, su helper bir request handler'dan asla cagrilmamali. Semgrep tam
bunda iyi, bu yuzden kit mekanizmaya desteklenen bir giris noktasi verir. **Mekanizma kitin, kurallar
senin** — projeye ozel hicbir sey burada shipping yapilmaz.

Kurallari repo kokunde **`semgrep-rules/`** icine koy (`.semgrep/`, `.semgrep.yml`, `.semgrep.yaml`
da calisir). Base ne ise ona **eklenir** — registry paketleri yerinde kalir:

```
semgrep cfg --config p/owasp-top-ten --config p/secrets --config p/javascript --config semgrep-rules (stack-auto + local)
```

Bu kompozisyon isin ozu. Onceden elle yazilmis bir kurala ulasmanin tek yolu `SEMGREP_CONFIGS`
vermekti; o da listeyi **degistirir** — bir kural kazanip OWASP'i, secrets'i ve tum stack paketlerini
sessizce kaybederdin, sonra o donmus liste stack buyudukce curur. Artik `SEMGREP_CONFIGS` yalniz
*base*'i belirler; yerel kurallar her durumda ustune eklenir ve `doctor` donmus bir override'in
hangi paketleri kacirdigini soyler.

Bir kural ve testi, yan yana:

```yaml
# semgrep-rules/tenant-scope.yaml
rules:
  - id: unscoped-tenant-lookup
    pattern: Model.objects.get(id=$X)
    message: tenant filtresi olmayan ORM sorgusu — tenant'lar arasi okuma
    severity: ERROR          # <- ERROR degilse KAPI OLMAZ (asagi bak)
    languages: [python]
```
```python
# semgrep-rules/tenant-scope.py
# ruleid: unscoped-tenant-lookup
Model.objects.get(id=order_id)
# ok: unscoped-tenant-lookup
Model.objects.filter(id=order_id, tenant=current_tenant)
```

Sonra `scan.sh rules-test` semgrep'in kendi test kosucusunu bunlarin uzerinde calistirir. Custom
kural da koddur: bir refactor sonrasi pattern sessizce eslesmeyi birakir ve kapi susar; test edilmemis
kural hic hata vermeden curur.

**`doctor`'in senin icin yuzeye cikardigi iki tuzak:**

```
local semgrep rules (yours, not shipped by the kit):
  ok  semgrep-rules — 2 rule(s), 1 gating
  !!  1 rule(s) NOT at ERROR -> WILL NOT GATE: bare-except-pass
  ok  rule tests present -> verify with: scan.sh rules-test
```

- `scan.sh sast` `--severity ERROR` ile kosar; `WARNING`/`INFO` yazilmis bir kural **yuklenir ve
  yoksayilir** — kural vardir, ama hicbir seyi dusurmez. Bilerek bir "advisory" katmani yok: kapi
  olmayan kapi, bu ozelligin kapattigi deligin ta kendisi.
- Testi olmayan kurallar isaretlenir, cunku bir kural sessizce boyle olur.

Tamamen kapatmak icin `SEMGREP_LOCAL_RULES=off`; baska yeri gostermek icin
`SEMGREP_LOCAL_RULES=<yollar>`. Kesif bu literal yollara sabitlidir — agac taranmaz; yani vendor'daki
bir kit kopyasi senin konfigurasyonuna asla kural ekleyemez ve bir kuralin test fixture'i senin
stack'inin parcasi sayilmaz.

**Sirlar icin ayni fikir.** `.gitleaks.toml` zaten bagli; gitleaks'in entropi kurallari duz bir
`PASSWORD=hunter2`'yi kacirir, o yuzden gercekten istedigin kurali ekle:

```toml
# .gitleaks.toml
[extend]
useDefault = true

[[rules]]
id = "plaintext-password-assignment"
description = "Config veya kodda duz metin parola atamasi"
regex = '''(?i)\b(password|passwd|pwd)\s*[:=]\s*['"]?[^\s'"$#{}]{6,}'''
[rules.allowlist]
regexes = ['''(?i)(example|dummy|changeme|placeholder|\$\{|process\.env|os\.getenv)''']
```

### Bir bulguyu bastirirken: raporlayan her yolu kapat

Allowlist **arac** basinadir; triyaj karari ise **bulgu** hakkindadir — ve bazi boyutlar tasarim
geregi ortusur. Bir bagimlilik CVE'sini ayni lockfile'dan **pip-audit, osv-scanner ve trivy**
birlikte okur ve farkli id'lerle raporlar (`PYSEC-…`, `CVE-…`, `GHSA-…` tek bir advisory'nin
alias'laridir). Tek yerde susturursan digerinden cozulmemis HIGH olarak geri doner — ve `SARIF=1`
ile Code Scanning'e kararin izi olmadan duser, cunku `kit.sarif` baska bir aracin run'ini dismiss
edemez.

| Bulgu | Raporlayan | Bastirma nereye yazilir |
|---|---|---|
| sir | `secret`, `staged` | satirda `# gitleaks:allow` ya da dar bir `.gitleaks.toml` kurali |
| SAST | `sast`, `changed` | `# nosemgrep: <rule-id>` + gerekce |
| **bagimlilik CVE** | **`py-deps` + `osv` + `container`** | **`.pip-audit-ignore` + `osv-scanner.toml` + `.trivyignore.yaml`** |
| IaC | `iac` | `#checkov:skip=<CHECK_ID>:<gerekce>` |
| CI workflow | `zizmor` | `# zizmor: ignore[<rule>]` |
| tekrar eden *yargi* FP'si | AI katmani | `.security-exclusions.md` |

`scan.sh allowlist` bunlari denetler — offline, tarama yok. **Suresi gecmis** ertelemeleri tarihiyle
adlandirir, **hic suresi olmayan** girdileri sayar (onlar bir daha asla sesini duyurmaz) ve bir
advisory'nin bir bagimlilik yolunda bastirilip **digerinde bulunmadigini** isaretler; ikisinde de
sifirdan farkli cikar. Durust siniri: capraz kontrol **birebir id** karsilastirir, yani alias ciftleri
(`PYSEC-…` / `CVE-…` / `GHSA-…`, ayni advisory) eslesmez — sessizlik "bosluk bulunamadi" demektir,
"kapsamdasin" degil. `doctor` tek satirlik hukmu tasir.

```
== allowlist audit (2026-08-23) ==
  !!  .pip-audit-ignore      EXPIRED GHSA-aaaa-bbbb-cccc (2026-07-01) — the deferral outlived its date
  ok  .pip-audit-ignore      3 entr(y|ies) · 1 expired · 1 with no expiry
  !!  GHSA-aaaa-bbbb-cccc is suppressed in .pip-audit-ignore but not in osv-scanner.toml
```

`scan.sh doctor` bu dosyalardan hangilerinin repoda oldugunu listeler; yarim uygulanmis bir bastirma
boylece gorunur olur. Iki aliskanlik bunu durust tutar: girdileri yazdiktan sonra **ilgili boyutlari
yeniden kos** (kosmadigin bastirma bir hipotezdir) ve **her erteleme icin bir son tarih yaz** —
`osv-scanner.toml` icinde `ignoreUntil`, digerlerinde `# expires YYYY-MM-DD — <ver> ile duzeldi`
yorumu. Elle senkron tutulan allowlist'ler curur: duzeltme gelince girdi *hepsinden* silinmeli,
unutulan biri o paketteki gelecek gercek bir CVE'yi sessizce bastirir.

## Derin (semantik) SAST — `/sec-sast-deep`

`scan.sh sast` (semgrep) **pattern-tabanli**: bilinen kotu-imzayi yakalar.
Authorization ve business-rule aciklari ise koddaki **niyet**e baglidir — pattern
degil **cagri-yolu** meselesi. `sec-sast-deep` skill'i o 4 sinifi Claude ile
derin tarar: yatay authz/IDOR, dikey authz/eksik-rol, business-logic ve
semantik/stack-ozel injection (second-order, wrapper-icinde gizli, semgrep'in
cagri-yolu boyunca kacirdigi ORM/SSTI/NoSQL idiom'lari). semgrep'i
**degistirmez, tamamlar**.

- **`scan.sh`'a GIRMEZ** (yargi, script degil); Claude'da `/sec-sast-deep` olarak kosulur.
- **Ne zaman:** cutover-oncesi (faz exit / version bump), yeni authz-yuzeyi sonrasi
  (yeni endpoint/resolver/admin-viewer/4-goz akisi), veya talep uzerine. Her push'ta DEGIL.
- Cikti ayni `sec-triage` akisina baglanir (findings dosyasi + takip-listesi terfi).
- Bagimsiz yazildi; `github.com/utkusen/sast-skills`'ten ilham (uc-fazli recon->verify->merge
  yapisi), kit'in triyaj akisina uyarlandi — kod/metin kopyalanmadi.

## AI/LLM guvenlik incelemesi — `/sec-ai-review`

Kod **bir LLM cagiriyorsa**, **tool/agent** sunuyorsa veya **RAG** yapiyorsa, klasik SAST
asil riski kapsamaz: guvenilmez metnin guclu bir sink'e ulasmasi. `sec-ai-review`,
`sec-sast-deep` gibi semantik bir skill — **OWASP LLM Top 10**'a eslenir: prompt injection
(direct/indirect), guvensiz cikti islemesi, asiri yetki, sistem-prompt/hassas-bilgi
sizintisi, model/veri tedarik zinciri. Pattern degil, veri/yetki akisini izler.

- **`scan.sh`'a GIRMEZ**; Claude'da `/sec-ai-review` olarak kosulur.
- **Ne zaman:** yeni bir AI-yuzeyi cikmadan once (modelin cagirabilecegi yeni tool, prompt'a
  beslenen yeni veri kaynagi, yeni otonom agent / MCP server), veya talep uzerine.
- Cikti ayni `sec-triage` akisina baglanir.
- Bagimsiz yazildi; `github.com/utkusen/awesome-ai-security` + OWASP LLM Top 10'dan ilham;
  yasayan bir checklist olarak kullanilir (tracker degil) — guncellik release ritminden gelir.

## Tehdit modelleme — `/sec-threat-model`

`sec-sast-deep`'ten daha yuksek irtifa (o somut kod aciklari bulur): `sec-threat-model` **saldiri
yuzeyini ve trust boundary'leri** haritalar ve *tasarim geregi ne ters gidebilir, ne savunulmamis*
diye sorar — **STRIDE + data-flow** ile. Yargi-only, her repoda yeniden kullanilabilir.

- **`scan.sh`'a GIRMEZ**; Claude'da `/sec-threat-model` olarak kosulur.
- **Ne zaman:** yeni bir subsystem / trust boundary, guvenlik tasarim incelemesi, cutover oncesi
  veya talep uzerine. Her push'ta degil.
- **Cikti:** yasayan bir `docs/security/threat-model-<TARIH>.md` (data-flow + STRIDE tablolari);
  somut bosluklar ayni `sec-triage` akisina (findings + takip) terfi eder.
- **Tamlik:** envanterdeki her oge (aktor, surec, veri deposu, veri akisi), tipine uyan her STRIDE
  kategorisine karsi kontrol edilir. Bos bir hucre varken model kapanmaz. Her hucrede bir tehdit
  ya da o ogeye ozgu bir gerekce olur. Surecler ve veri depolari icin, kurcalamanin fark edilip
  edilmeyecegi de sorulur.

## Tek komut — `/sec-audit`

Secmek istemiyorsan: `/sec-audit` orchestrator giris noktasidir — `scan.sh all` kosar,
triage eder (exclusions → reachability → confidence), sonra **yalniz reponun gerektirdigi**
deep paslari kosar — authz yuzeyi varsa `sec-sast-deep`, kod LLM cagiriyorsa `sec-ai-review`,
yeni subsystem icin `sec-threat-model` (veya `deep` ile hepsi). Token harcamadan once *hangi*
deep pasi *neden* kosacagini soyler ve tek `findings-<TARIH>.md` yazar.

## Hangi skill ne siklikla (kadans)

| Skill | Kadans | Tetik |
|---|---|---|
| `/sec-audit` | **her zaman** — tek-komut giris noktasi | "bu repoyu audit et" / PR oncesi; dogru seyleri senin yerine kosar |
| `/sec-triage` | **rutin** — her bulgulu taramadan sonra | pre-push blok · paket ekledikten sonra · haftalik tarama |
| `/sec-sast-deep` | **periyodik / kilometre tasi** (her push'ta degil) | cutover oncesi, veya yeni authz yuzeyi (endpoint/rol/4-goz) |
| `/sec-ai-review` | **periyodik / kilometre tasi** (her push'ta degil) | yeni AI yuzeyi (LLM cagrisi / tool / agent / RAG / MCP); LLM yoksa atla |
| `/sec-threat-model` | **periyodik / kilometre tasi** (her push'ta degil) | yeni subsystem / trust boundary, veya guvenlik tasarim incelemesi |

Release/cutover kapisinda ucuz → pahali kos:
`scan.sh all` → `/sec-triage` → `/sec-sast-deep` (authz yuzeyi varsa) →
`/sec-ai-review` (LLM varsa) → bulgulari konsolide et → fix/allowlist/takip → temiz tara.
Iki derin skill token-maliyetli yargi pasidir — tetik-bazli, her push'ta degil; ciktilari
ayni `findings-DATE.md`'ye eklenir.

## "Triyaj dosyasini ne zaman/nasil uretirim?" (tetikleme)

**Tarama dosya URETMEZ; triyaj uretir.** Ayrim kasitli: `findings-*.md`
"gercek mi FP mi + ne yapildi" YARGISI icerir — bunu Claude yapar, saf script degil.

Kullanicinin hatirlamasi GEREKMEZ; tetikleme kendini gosterir:
1. **Her tarama sonunda** (make veya scan.sh) konsola sabit yonerge basilir:
   `SONRAKI ADIM — triyaj icin Claude Code'da: /sec-triage`.
2. **scan.sh** ayrica ham ciktiyi `docs/security/scan-findings/raw-<BUGUN>.log`'a
   yazar — klasorde duran gorunur bir "yapilacak" izi (transient). Ilk tarama
   `scan-findings/.gitignore` yazar: triyaj kaydi `findings-*.md` disindaki tum ciktilari
   git disinda tutar. O `.gitignore`'u commit et; scan.sh var olani asla ezmez. Tarayicilarin
   kendisi bu klasoru hic okumaz (semgrep `--exclude`, trivy `--skip-dirs`): burasi kaynak kodun
   degil, taramanin ciktisi. Onceden log'larini bir kez commit etmis bir repo, bu log'larin
   "icinde" bulgu aliyordu. Git gecmisine gercekten girmis bir secret'i ise `secret` boyutu
   (gitleaks, tum gecmis) yakalamaya devam eder.
3. **Claude'da `/sec-triage`** calistir (argumansiz): skill once `raw-<BUGUN>.log`'u
   okur (yoksa taramayi kendi kosar), her bulgu icin gercek/FP karari verir,
   `findings-<BUGUN>.md`'yi yazar, FP->allowlist / gercek->fix uygular.

Yani: **her zaman Claude** (yargi gerektigi icin), ama **ne zaman** belli —
tarama "simdi /sec-triage" diyene kadar; temiz tarama (0 bulgu) icin gerekmez.
Otomasyon istersen: bir hook'tan `claude -p "/sec-triage"` headless cagrilabilir
(her taramada token harcar; etkilesimli kullanimda onerilmez).

## Yapilandirma (proje-basina)

Kit **sifir-config calisir** (default `SAST_PATHS=.` tum repo, semgrep
node_modules/.git/.venv atlar; `TF_DIR` ilk `*.tf`'den auto; js/py paket
yoneticisi auto-detect). **Semgrep kural setleri stack-aware**: `SEMGREP_CONFIGS`
set degilse `scan.sh` repodaki stack'e gore pack secer — taban `p/owasp-top-ten` +
`p/secrets`, ustune tespit edilen dil/framework pack'leri (`p/python`/`p/django`,
`p/javascript`/`p/typescript`/`p/react`, `p/golang`, `p/java`, `p/php`, `p/ruby`,
`p/csharp`) — boylece her proje kendi injection kurallarini alir. `scan.sh doctor`
secilen seti yazar. Ozellestirme icin proje-basina bir dosya:

1. `install.sh` kurulumda repo kokune **`.security-audit.conf`** olusturur
   (sablon: `security-audit.conf.example`).
2. Degerleri projene gore ayarla ve **repo'ya commit et** (ekip paylasimi):
   ```sh
   : "${SAST_PATHS:=backend frontend}"     # kaynak dizinleri daralt (olmayan dizin atlanir, soylenir)
   : "${TF_DIR:=infra/terraform}"          # terraform dizini
   # : "${JS_DIRS:=frontend}"              # js-deps: JS uygulamasi nerede (asagi bak)
   # : "${PY_VENV:=/opt/venvs/myapp}"      # py-deps: repo disindaki bir venv'i denetle (asagi bak)
   # : "${SEMGREP_CONFIGS:=--config p/python --config p/react ...}"  # set degil = stack-auto; override icin set et
   ```
3. `scan.sh` bunu otomatik okur (veri olarak; asla calistirmaz).

**`js-deps` dizinini sansa gore degil, lockfile'a gore secer.** Tracked her `package.json`
degerlendirilir; vendor yollari (`JS_SKIP_RE`: `node_modules`, `vendor`, `static`, `assets`,
`dist`, …) ve lockfile'i olmayan dizinler dusulur — lockfile yoksa cozulmus surum yoktur, yani
denetlenecek bir sey de yoktur: not dusulerek atlanir, hata sayilmaz. Geriye kalan dizinlerin
**hepsi** denetlenir, sadece ilki degil. Uygulaman bu sezginin bulamayacagi bir yerdeyse (ya da
repodaki tek `package.json` dosyalari repoya girmis front-end asset'leriyse) **`JS_DIRS`** ayarla,
arama tumuyle devre disi kalir.

**`py-deps` bulamadigi bir ortam hakkinda asla yesil demez.** Repoda bir `.venv` varsa pip-audit onu
denetler. Aktif bir `VIRTUAL_ENV` ancak gercek bir venv ise (`pyvenv.cfg` tasiyorsa) ve **bu repo
icindeyse** sayilir; baska bir projenin venv'i ya da pyenv'in global yorumlayicisi bir uyariyla
yok sayilir, cunku sonucu bu repo hakkinda bir sey soylemez. Baska yerde duran bir venv'i bilerek
denetlemek icin **`PY_VENV`** ayarla; kosu hangi ortami neden denetledigini yazar. Yoksa — konteynerde kosan bir proje icin normal olan sekil —
ortamdaki bos yorumlayiciyi denetlemek *hicbir seyi* denetlemek demektir; bu yuzden kit commit'lenmis
manifest'leri (`requirements*.txt`, `uv.lock`, `Pipfile.lock`, `poetry.lock`, `pdm.lock`) bunun
yerine **osv-scanner** ile okur: statik olarak, hicbir sey build edilmez veya kurulmaz. (`pip-audit -r`
bilerek kullanilmiyor — bir virtualenv yaratip dosyayi kuruyor, yani bagimlilik agacinin build
script'lerini calistiriyor; kitin `OSV_CALL_ANALYSIS=rust` icin reddettigi seyin aynisi.) Ne ortam ne
de okunabilir manifest varsa — ornegin yalin bir `pyproject.toml` — boyut **`indeterminate`** (cikis
kodu 3) doner: bloklamaz, pass sayilmaz ve kosu bunu yuksek sesle soyler. `summary.json` bunu
`"status": "indeterminate"` olarak kaydeder.

**Config veridir, kod degil** (1.22'den beri). `.security-audit.conf` commit'lenir; yani checkout
edilmis bir branch'te o branch'i yazanindir. Bu yuzden `scan.sh` onu satir satir ayristirir, asla
source etmez: degerler literaldir (`$` genisletmesi, komut ikamesi yok), ortam degiskeni her zaman
dosyayi ezer, `SKIP_SECURITY` yalnizca ortamdan okunur. Asagidakilerden biri olan satir
**uygulanmaz** ve satir numarasiyla soylenir:
- sozdizimi hatasi;
- `scan.sh`'in okumadigi bir ayar (yazim hatasi aksi halde sessizce yok sayilirdi);
- komut calistiran bir satir;
- bir degerin icinde komut ikamesi;
- yanlis tipte bir deger (tam sayi olmayan bir bekleme suresi, `SCAN_OFFLINE=yes`).

Bunlar uyaridir, asla blok degil. Kapanis ozetinde `── config: N warning(s)` satiri olarak,
`summary.json`'da `config.warnings` altinda, tam listeyle de `scan.sh doctor` / `scan.sh verify`'da
gorunur.

**Onculuk:** `env > .security-audit.conf > default`. `:=` formu sayesinde
tek-seferlik override icin env kullan: `SAST_PATHS="lib" bash scan.sh sast`.

Pin'ler de ayni dosyadan: `GITLEAKS_VER` / `TRIVY_VER` / `SYFT_VER`.

### Triyaj exclusion'lari (sinyal kontrolu)
`install.sh` ayrica **`.security-exclusions.md`** olusturur (sablon: `exclusions.example.md`).
Claude triyaj skill'leri bunu **once** okur ve do-not-report sinifina (DoS, test-only dosya,
memory-safe diller, UUID-tahmini, trusted env-var…) veya bir precedent varsayimina uyan
bulgulari otomatik duser — sonra **confidence-skorlu bir dogrulama pasi** kosar ve yalniz ≥ 0.7
bulgulari raporlar (gerisi kayit altinda "Suppressed" bolumune gider). Projene gore ayarla ve
commit et; tekrar eden false-positive gurultusunu deterministik olarak yok eder.

## Karsilastirma
Ticari bir **hepsi-bir-arada SaaS** platformu ve **Semgrep** ile uc-yonlu, guncel tutulan ozellik karsilastirmasi — kitin bilerek
kapsam disi biraktiklari ve planlananlar (🔜) dahil —
[docs/compare/feature-comparison.md](docs/compare/feature-comparison.md) dosyasinda (Ingilizce). Yeni
ozellikler ciktikca guncellenir.

## HARD sinir
Bu araclar **ic kanit** uretir. PCI DSS Req 11.3.2 ASV scan ve Req 11.4 pentest
**yerine gecmez** — onlar dis-makam/gated. Kit onlari kapatmaz; sadece kod-icine
sizmis sorunlari erken yakalar.

## Guvenlik & guven
Public ve [MIT](LICENSE) lisansli, yani **herkes forklayip degistirebilir** (skill'ler dahil —
onlar AI talimatidir). **Tek resmi repo** `github.com/boraeresici/security-audit-kit`;
`bootstrap.sh` varsayilan olarak oraya bakar, bir fork'tan kurmak icin `KIT_REPO`'yu *bilerek*
override etmen gerekir. Fork'u sen yonetiyorsan: `main`'in hangi CI kontrollerini zorunlu tuttugu
repo admin'inin secimidir, `plugin` istege baglidir (RELEASING.md → *Branch protection*). Kit **ic kanit uretir, garanti yok**. Bir tag/SHA pinle, **skill'leri
calistirmadan once incele**, update'te diff'i gozden gecir. Tam guven modeli, tedarik-zinciri
rehberi ve zafiyet bildirimi: [SECURITY.md](SECURITY.md). Kitin kendisinin neyi okudugu, yazdigi ve calistirdigi, hangi
yetkilerle, [docs/threat-model.md](docs/threat-model.md) belgesinde. Kitin kendisi Kasim 2026'da hedef
olarak incelendi; her bulgu yeniden uretildi ve 1.22'de bir regresyon testiyle duzeltildi:
[docs/reviews/security-review-2026-11-20.md](docs/reviews/security-review-2026-11-20.md). Kisaca:
- `.security-audit.conf` veridir: ayristirilir, asla source edilmez; duz ayar olmayan satir uygulanmaz ve adiyla soylenir.
- Git hook'lari vendor edilmis agactan degil `.git/` icinden calisir ve kurulumdakinden farkli bir kiti calistirmaz.
- Docker tarayicilari repoyu salt-okunur okur.
- Skill'ler repodaki metni kanit sayar, asla talimat degil.
- Kit taranan projeyi asla build etmez ya da calistirmaz (tek istisna, istege bagli rust call analysis).
- **Makineden ne cikar:** hicbir tarayici kaynak kodu gondermez; kitin sunucusu ya da telemetrisi yok.
  Bagimlilik sorgulari paket adlarini ve surumlerini advisory servislerine gonderir (PyPI, osv.dev,
  JS registry). semgrep kural paketlerini adiyla indirir, trivy DB'sini indirir. AI katmani,
  agent'in okudugunu agent'in model saglayicisina gonderir. Komut basina tablo ve offline calistirma:
  [docs/data-flow.md](docs/data-flow.md). Gizlilik politikasi (Ingilizce): [PRIVACY.md](PRIVACY.md).

## Lisans
[MIT](LICENSE) — [studiobinary.co](https://studiobinary.co) tarafindan gelistirildi.
