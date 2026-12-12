---
layout: post
categories:
  - geek
  - security
  - privacy
title: "Data you never kept can't be stolen"
date: '2026-12-12 05:45:00 +0000'
og_image: /images/2026-12-12-data-you-never-kept-cant-be-stolen-og.jpeg
og_image_alt: "In a world of Woolworths and Australia Posts, be more DuckDuckGo. Data you never kept can't be stolen."
---

So far this December, more than twenty Australian organisations and at least two
government agencies have [disclosed cyber incidents][december-incidents].
[Woolworths][woolworths-asx] said about 14 million customer records (including
mine) had been accessed. [Australia Post][auspost-incident], according to
[reporting][abc-auspost], said about five million customers were affected. The
pace is picking up, and AI is part of the reason. Attackers can do more, and
faster, with less skill. Defenders get faster tools too, but the landscape is
changing rapidly. If attacks continue to get faster and more numerous, each
record our organisations hold is at greater risk of being stolen. Holding less
is a defence that still helps when tools on both sides get cheaper.

Data you never kept can't be stolen.

## The Woolworths problem

I haven't used a Woolworths Everyday Rewards card in more than six years.
Woolworths still held my name, date of birth, address, phone number and card
number. I didn't choose to be in its database. I had simply stopped using the
card, and the data stayed.

When a company is breached, the headlines focus on how the attackers got in.
The quieter failure is what was still there to take: data kept because nobody
decided to delete it, long after the relationship that justified collecting it
had ended. I have asked Woolworths to erase my records. My request is pending.

## Keep less

[Data minimisation][fowler] is the practice of collecting only what you need, and
keeping it only as long as you need it. Martin Fowler explains it well in his
short article on [Datensparsamkeit][fowler], the German word for the same idea.

Reading [Hannah Fry's *Hello World*][hello-world] made me think hard about
loyalty cards. They trade a small discount for a detailed record of what you
buy, when and where. The bargain is easy to accept one checkout at a time. The
bill arrives years later, when a company you stopped using long ago exposes
your data to the internet.

For the last decade or more, the default seems to have been to keep everything.
We should be holding and sharing far less. That will not happen by accident.
Individuals, organisations, technologists and governments all have to make
changes.

## The Wrapped problem

Loyalty schemes are not the only way we feed those databases. Sometimes we
celebrate them.

Every December, many of us share a Spotify Wrapped summary. It feels like a
gift, and it is also free marketing. Spotify's own explanation says [Wrapped
counts listening from 1 January to mid-November][wrapped-calc]. Its [extended
streaming history][spotify-data] covers the whole life of your account.

The 2026 "[Audio Twin][audio-twin]" feature matches you with a stranger who has
similar listening habits. It shows their age, city, star sign and listening
times. [Some privacy commentators][cybernews-twin] have warned that combinations
like these can help build a profile of a person, especially once the cards leave
Spotify and land on third-party "finder" sites.

Your Wrapped is a highlight reel of a much bigger record. It works because the
data is valuable to marketers, and users share the proof for free.

Woolworths is the involuntary version of the problem: I had stopped shopping
with the card, and my details stayed anyway. Wrapped is the willing version: we
are still listening, still being recorded, and we post the summary ourselves.
Both leave the same question. How much of that record should exist at all?

The alternative exists. DuckDuckGo's 2026 recap read [“We know nothing about
your 2026”][ddg-wrapped]. That is a choice a company can make.

![DuckDuckGo 2026 Wrapped: Welcome to your 2026 Wrapped. Small problem. We don't track you. So we made it all up.][ddg-wrapped-image]

_DuckDuckGo's 2026 Wrapped. Image: [DuckDuckGo][ddg-wrapped]._

## What should change

### Organisations

Organisations can start by asking three questions. Do we need this data? How
long do we need it? Could we store the answer instead?

Age checks are a good example. The [OAIC's guidance on age assurance][oaic-age]
says an age check should confirm an age, not verify an identity. If a company
takes a copy of an identity document to run that check, it should delete the
copy once the check is done, not keep it “just in case”.

The government's [age assurance trial][age-trial] found that most providers
returned only a yes-or-no result such as “over 18”. A minority kept full
biometric or document data for everyone, against the possibility of future
investigations. Store the answer, not the evidence. A tick that says someone
was old enough to buy wine does not need a scan of their licence sitting in a
database forever.

The same pattern shows up far beyond age checks. A delivery needs an address
for a day. A support chat needs a phone number for a week. A marketing team
wants a date of birth “for personalisation” and never schedules a review. If
nobody owns the expiry date, the database becomes a liability with a logo on
it.

### Technologists

I spent years on a team that looked after billing details kept because the law
required it. Keeping them was not optional. Protecting them was. We separated
them, restricted who could read them, and deleted them when the legal period
ended.

That experience gives me three practices:

- **Delete by default.** Every field needs a reason and an expiry date.
- **Store the answer, not the evidence.** Keep “age verified”, not the licence.
- **Lock away what the law makes you keep.** Put it in a separate store,
  encrypted at rest and in transit, with its own access controls. Use separate
  keys so that access to one record does not unlock the rest.

### Governments

Governments can help in three ways.

**Lock and Alert.** After a month like this one, stolen identity details do not
stay theoretical. Everyone should be able to lock their credit file for free,
for as long as they like, and get an alert whenever someone tries to check it.
Today, [protection is generally limited][ndh-credit] to people who already
suspect fraud, and it is temporary. The United States has allowed [free credit
freezes since 2018][cfpb-freeze]. Australia should make the stronger version
ordinary, not exceptional.

**A legal duty to delete.** The Prime Minister has said the [next privacy
tranche][pm-privacy], due next year, will be about minimising data collection
and deleting data no longer needed. That is the right direction. Guidance and
good intentions are not enough when the commercial default is to keep
everything “in case it is useful later”. Minimisation and deletion should be
law, with consequences for breaking it.

**A pause on facial recognition until clear rules exist.** Retail facial
recognition should not be rolled out before the rules are set.

## What can we do?

Protecting yourself won't fix the system. Organisations and governments still
have to change the defaults. Until they do, a few personal habits reduce how
much of you is sitting in the next database that gets exposed.

- **Join fewer rewards schemes.** Only join where the value is clear, and ask
  what the data is used for.
- **Use a unique masked email address for every account.** If one leaks, you can
  switch off that address without changing your own. [Fastmail's Masked
  Email][fastmail-masked] is excellent for this. [Apple's Hide My
  Email][hide-my-email] (included with iCloud+) is another easy start. I have no
  commercial interest in either.
- **Never reuse passwords.** Use a password manager, such as [iCloud
  Keychain][icloud-keychain] or [1Password][1password]. I have no commercial
  interest in either.

These steps are a shield, not a substitute. The system should be doing this
work for you. Until it does, holding less of yourself in other people's
databases is still worth doing.

Data you never kept can't be stolen.

## Further reading

- [Martin Fowler: Datensparsamkeit][fowler]
- [OAIC: Age assurance technologies and privacy obligations][oaic-age]
- [Age Assurance Technology Trial final report][age-trial]
- [Spotify: How Wrapped is calculated][wrapped-calc]
- [Spotify: Understanding your data][spotify-data]
- [Prime Minister's press conference, 11 December 2026][pm-privacy]
- [Hannah Fry, *Hello World*][hello-world]

<!-- links -->

[december-incidents]: https://notiondigitalforensics.com.au/majorevent/australian-cyber-attacks-december-2026/
[woolworths-asx]: https://cdn-api.markitdigital.com/apiman-gateway/ASX/asx-research/1.0/file/2924-03171067-2A1715051
[auspost-incident]: https://auspost.com.au/disruptions-and-updates/domestic-service-updates/cyber-security-incident
[abc-auspost]: https://www.abc.net.au/news/2026-12-08/australia-post-hack-exposes-data-of-5-million-australians/107477284
[fowler]: https://martinfowler.com/bliki/Datensparsamkeit.html
[hello-world]: https://hannahfry.co.uk/hello-world
[wrapped-calc]: https://support.spotify.com/us/article/spotify-wrapped-calculation/
[spotify-data]: https://support.spotify.com/us/article/understanding-your-data/
[audio-twin]: https://newsroom.spotify.com/2026-12-02/wrapped-explained-listening-receipts/
[cybernews-twin]: https://cybernews.com/tech/find-spotify-audio-twin/
[ddg-wrapped]: https://www.reddit.com/r/duckduckgo/s/KDBAXVMwcB
[ddg-wrapped-image]: /images/2026-12-12-data-you-never-kept-cant-be-stolen.jpeg "DuckDuckGo 2026 Wrapped"
[oaic-age]: https://www.oaic.gov.au/privacy/privacy-guidance-for-organisations-and-government-agencies/organisations/age-assurance-technologies-and-privacy-obligations
[age-trial]: https://www.infrastructure.gov.au/department/media/publications/age-assurance-technology-trial-final-report
[ndh-credit]: https://ndh.org.au/debt-problems/bad-credit-rating/get-your-credit-report/
[cfpb-freeze]: https://www.consumerfinance.gov/archive/blog/free-credit-freezes-are-here/
[pm-privacy]: https://www.pm.gov.au/media/press-conference-sydney-41
[fastmail-masked]: https://www.fastmail.com/features/masked-email/
[hide-my-email]: https://support.apple.com/en-au/105078
[icloud-keychain]: https://support.apple.com/en-au/108341
[1password]: https://1password.com/
