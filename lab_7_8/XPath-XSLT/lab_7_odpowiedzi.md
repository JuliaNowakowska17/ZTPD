# XPath – Zadania (XSLT i XQuery)

## Część 1: XPath w XSLT (`swiat.xsl`)

### Zadanie 9
```xml
<xsl:apply-templates select="SWIAT/KRAJE/KRAJ"/>
```

### Zadanie 11
```xml
<xsl:apply-templates select="SWIAT/KRAJE/KRAJ[@KONTYNENT='k1']"/>
```

### Zadanie 12
```xml
<xsl:apply-templates select="SWIAT/KRAJE/KRAJ[@KONTYNENT=/SWIAT/KONTYNENTY/KONTYNENT[NAZWA='Europe']/@ID]"/>
```

### Zadania 13–15
Pod znacznikiem `</table>`:
```xml
Liczba krajów: <xsl:value-of select="count(SWIAT/KRAJE/KRAJ[@KONTYNENT=/SWIAT/KONTYNENTY/KONTYNENT[NAZWA='Europe']/@ID])"/>
```

### Zadania 16–19
W pierwszym szablonie (nagłówek tabeli):
```xml
<tr><th>lp</th><th>Kraj</th><th>Stolica</th></tr>
```
W drugim szablonie (`<xsl:template match="*">`):
```xml
<xsl:template match="*">
    <tr>
        <td><xsl:value-of select="position()"/></td>
        <td><xsl:value-of select="NAZWA"/></td>
        <td><xsl:value-of select="STOLICA"/></td>
    </tr>
</xsl:template>
```

### Zadania 20–21
```xml
<xsl:apply-templates select="SWIAT/KRAJE/KRAJ[@KONTYNENT=/SWIAT/KONTYNENTY/KONTYNENT[NAZWA='Europe']/@ID]">
    <xsl:sort select="NAZWA"/>
</xsl:apply-templates>
```

---

## Część 2: XPath w XQuery (`zapytania.xquery` – `swiat.xml`)

### Zadanie 26
```xquery
for $k in doc('file:///C:/Users/Julia/Desktop/Studia/ZTPD/XPath-XSLT/XPath-XSLT/swiat.xml')/SWIAT/KONTYNENTY/KONTYNENT
return <KRAJ>
{$k/NAZWA, $k/STOLICA}
</KRAJ>
```

### Zadanie 27
```xquery
for $k in doc('file:///C:/Users/Julia/Desktop/Studia/ZTPD/XPath-XSLT/XPath-XSLT/swiat.xml')/SWIAT/KRAJE/KRAJ
return <KRAJ>
{$k/NAZWA, $k/STOLICA}
</KRAJ>
```

### Zadanie 28
```xquery
for $k in doc('file:///C:/Users/Julia/Desktop/Studia/ZTPD/XPath-XSLT/XPath-XSLT/swiat.xml')/SWIAT/KRAJE/KRAJ[starts-with(NAZWA, 'A')]
return <KRAJ>
{$k/NAZWA, $k/STOLICA}
</KRAJ>
```

### Zadanie 29
```xquery
for $k in doc('file:///C:/Users/Julia/Desktop/Studia/ZTPD/XPath-XSLT/XPath-XSLT/swiat.xml')/SWIAT/KRAJE/KRAJ[substring(NAZWA, 1, 1) = substring(STOLICA, 1, 1)]
return <KRAJ>
{$k/NAZWA, $k/STOLICA}
</KRAJ>
```

### Zadanie 30
```xquery
doc('file:///C:/Users/Julia/Desktop/Studia/ZTPD/XPath-XSLT/XPath-XSLT/swiat.xml')//KRAJ
```

---

## Część 3: XPath na dokumencie `zesp_prac.xml`


### Zadanie 31 – Wyświetlenie korzenia dokumentu
```xquery
doc('file:///SCIEZKA_DO_PLIKU/zesp_prac.xml')
```

### Zadanie 32
```xquery
doc('file:///SCIEZKA_DO_PLIKU/zesp_prac.xml')//NAZWISKO
```

### Zadanie 33
```xquery
doc('file:///SCIEZKA_DO_PLIKU/zesp_prac.xml')/ZESPOLY/ROW[NAZWA='SYSTEMY EKSPERCKIE']/PRACOWNICY/ROW/NAZWISKO/text()
```

### Zadanie 34
```xquery
count(doc('file:///SCIEZKA_DO_PLIKU/zesp_prac.xml')/ZESPOLY/ROW[ID_ZESP=10]/PRACOWNICY/ROW)
```

### Zadanie 35
```xquery
doc('file:///SCIEZKA_DO_PLIKU/zesp_prac.xml')//PRACOWNICY/ROW[ID_SZEFA=100]/NAZWISKO
```

### Zadanie 36
```xquery
sum(doc('file:///SCIEZKA_DO_PLIKU/zesp_prac.xml')/ZESPOLY/ROW[PRACOWNICY/ROW/NAZWISKO='BRZEZINSKI']/PRACOWNICY/ROW/PLACA_POD)
```