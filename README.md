# Din bot

Startpunkten för Discord-boten i Programmering 2.

1. Tryck på **Fork** högst upp på den här sidan. Då får du din egen kopia.
2. Klona din kopia till datorn.
3. Kör `bundle install` i mappen. Det hämtar discordrb.
4. Följ uppgiften på [kurssajten](https://ntijoh.github.io/programmering-2/uppgifter/).

Committa och pusha minst en gång varje lektion.

## Vad som ligger här

* `bot.rb` är en bot som svarar på `!hej`. Du kör den med `ruby bot.rb` och stänger av den
  med Ctrl+C.
* `Gemfile` säger att projektet behöver discordrb.
* `token.txt` finns inte än. Du skapar den själv, med botens token som enda innehåll.
  Filen står i `.gitignore` och ska aldrig in i git: den som har din token kan styra din
  bot.

När boten startar skriver discordrb att libsodium saknas. Det gäller röstkanaler och
spelar ingen roll här.
