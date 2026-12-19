<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0">
    <xsl:output method="html" encoding="UTF-8"/>

    <xsl:template match="/">
        <html>
            <head>
                <title>Zespoły i pracownicy</title>
            </head>
            <body>
                <h1>ZESPOŁY:</h1>
                <ol>
                    <xsl:apply-templates select="ZESPOLY/ROW" mode="lista"/>
                </ol>
                <xsl:apply-templates select="ZESPOLY/ROW" mode="szczegoly"/>
            </body>
        </html>
    </xsl:template>

    <!-- Zad. 9: lista z linkami -->
    <xsl:template match="ZESPOLY/ROW" mode="lista">
        <li>
            <a href="#{ID_ZESP}">
                <xsl:value-of select="NAZWA"/>
            </a>
        </li>
    </xsl:template>

    <!-- Zad. 7, 8, 9, 10, 13, 14: szczegóły zespołu -->
    <xsl:template match="ZESPOLY/ROW" mode="szczegoly">
        <h2 id="{ID_ZESP}">
            NAZWA: <xsl:value-of select="NAZWA"/>
        </h2>
        <p>
            ADRES: <xsl:value-of select="ADRES"/>
        </p>

        <xsl:if test="count(PRACOWNICY/ROW) &gt; 0">
            <table border="1" cellpadding="4" cellspacing="0">
                <thead>
                    <tr>
                        <th>Nazwisko</th>
                        <th>Etat</th>
                        <th>Zatrudniony</th>
                        <th>Placa pod.</th>
                        <th>Szef</th>
                    </tr>
                </thead>
                <tbody>
                    <xsl:apply-templates select="PRACOWNICY/ROW">
                        <xsl:sort select="NAZWISKO"/>
                    </xsl:apply-templates>
                </tbody>
            </table>
        </xsl:if>

        <p>Liczba pracowników: <xsl:value-of select="count(PRACOWNICY/ROW)"/></p>
    </xsl:template>

    <!-- Zad. 8, 11, 12: pojedynczy wiersz pracownika -->
    <xsl:template match="PRACOWNICY/ROW">
        <tr>
            <td><xsl:value-of select="NAZWISKO"/></td>
            <td><xsl:value-of select="ETAT"/></td>
            <td><xsl:value-of select="ZATRUDNIONY"/></td>
            <td><xsl:value-of select="PLACA_POD"/></td>
            <td>
                <xsl:choose>
                    <xsl:when test="string-length(ID_SZEFA) &gt; 0">
                        <xsl:value-of select="//PRACOWNICY/ROW[ID_PRAC = current()/ID_SZEFA]/NAZWISKO"/>
                    </xsl:when>
                    <xsl:otherwise>brak</xsl:otherwise>
                </xsl:choose>
            </td>
        </tr>
    </xsl:template>
</xsl:stylesheet>