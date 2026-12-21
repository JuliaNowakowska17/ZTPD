Zad 5
doc("db/bib/bib.xml")/bib/book/author/last

Zad 6
for $b in doc("db/bib/bib.xml")/bib/book
for $a in $b/author
for $t in $b/title
return
  <ksiazka>
    {$a}
    {$t}
  </ksiazka>

Zad 7
for $b in doc("db/bib/bib.xml")/bib/book
for $a in $b/author
for $t in $b/title
return
  <ksiazka>
    <autor>{$a/last/text()}{$a/first/text()}</autor>
    <tytul>{$t/text()}</tytul>
  </ksiazka>

Zad 8
for $b in doc("db/bib/bib.xml")/bib/book
for $a in $b/author
for $t in $b/title
return
  <ksiazka>
    <autor>{concat($a/last, " ", $a/first)}</autor>
    <tytul>{$t/text()}</tytul>
  </ksiazka>

Zad 9
<wynik>
{for $b in doc("db/bib/bib.xml")/bib/book
for $a in $b/author
for $t in $b/title
return
  <ksiazka>
    <autor>{concat($a/last, " ", $a/first)}</autor>
    <tytul>{$t/text()}</tytul>
  </ksiazka>}
</wynik>

Zad 10
<imiona>
{
  for $f in doc("db/bib/bib.xml")/bib/book[title = "Data on the Web"]/author/first
  return <imie>{$f/text()}</imie>
}
</imiona>

Zad 11
a) 
<DataOnTheWeb>
{
  doc("db/bib/bib.xml")/bib/book[title = "Data on the Web"]
}
</DataOnTheWeb>

b)
<DataOnTheWeb>
{
  for $b in doc("db/bib/bib.xml")/bib/book
  where $b/title = "Data on the Web"
  return $b
}
</DataOnTheWeb>

Zad 12
<Data>
{
  for $b in doc("db/bib/bib.xml")/bib/book
  where contains($b/title, "Data")
  for $a in $b/author
  return <nazwisko>{$a/last/text()}</nazwisko>
}
</Data>

Zad 13
<Data>
{
  for $b in doc("db/bib/bib.xml")/bib/book
  where contains($b/title, "Data")
  return(
    $b/title,
    for $a in $b/author
    return <nazwisko>{$a/last/text()}</nazwisko>
  )
}
</Data>

Zad 14
for $b in doc("db/bib/bib.xml")/bib/book
where count($b/author) <= 2
return $b/title

Zad 15
for $b in doc("db/bib/bib.xml")/bib/book
return (
  <ksiazka>
  {$b/title}
  <autorow>{count($b/author)}</autorow>
  </ksiazka>
)

Zad 16
let $lata := doc("db/bib/bib.xml")/bib/book/@year
return <przedział>{min($lata)} {max($lata)}</przedział>

Zad 17
let $ceny := doc("db/bib/bib.xml")/bib/book/price
return <różnica>{max($ceny) - min($ceny)}</różnica>

Zad 18
<najtańsze>
{
  let $min := min(doc("db/bib/bib.xml")/bib/book/price)
  for $b in doc("db/bib/bib.xml")/bib/book[price = $min]
  return
    <najtańsza>
      {$b/title}
      {$b/author}
    </najtańsza>
}
</najtańsze>

Zad 19
for $nazwisko in distinct-values(doc("db/bib/bib.xml")/bib/book/author/last)
return
  <autor>
    <last>{$nazwisko}</last>
    {
      for $b in doc("db/bib/bib.xml")/bib/book[author/last = $nazwisko]
      return $b/title
    }
  </autor>

Zad 20
<wynik>
{
  collection("db/shakespeare")/PLAY/TITLE
}
</wynik>

Zad 21
for $p in collection("db/shakespeare")/PLAY
where some $l in $p//LINE satisfies contains($l, "or not to be")
return $p/TITLE

Zad 22
<wynik>
{
  for $p in collection("db/shakespeare")/PLAY
  return
    <sztuka tytul="{$p/TITLE/text()}">
      <postaci>{count($p/PERSONAE//PERSONA)}</postaci>
      <aktow>{count($p/ACT)}</aktow>
      <scen>{count($p//SCENE)}</scen>
    </sztuka>
}
</wynik>