require_relative "quote_book"

book = QuoteBook.new
book.add("Det fungerade på min dator.")
book.add("Först gör man det, sedan gör man det rätt.")
puts book.count
puts book.random

book.add("   ")
puts "Klart."
