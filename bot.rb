require "discordrb"
require "net/http"
require "json"
require_relative "quote_book"

# empty struct for simpler error handling
class ApiError < StandardError
end

def dawg(args)
  # default to random
  url = "https://dog.ceo/api/breeds/image/random"

  # parse potential arguments
  if args.length >= 2
    # get specific breed & sub breed
    url = "https://dog.ceo/api/breed/#{args[0]}/#{args[1]}/images/random"
  elsif args.length == 1
    # get specific breed
    url = "https://dog.ceo/api/breed/#{args[0]}/images/random"
  end

  # exec request
  begin
    body = Net::HTTP.get(URI(url))
    data = JSON.parse(body)

    if data["status"] == "success"
      return data["message"]
    elsif data["code"] == 404
      # 404 *probably* means invalid breed
      #event.respond("Jag kunde inte hitta den rasen.")
      
      body = Net::HTTP.get(URI("https://dog.ceo/api/breeds/list/all"))
      data = JSON.parse(body)

      if data["status"] != "success"
        raise ApiError
      end

      # transform to human readable output
      # capitalize each sub breed and join to comma seperated list
      data["message"].transform_values! do |v|
        v.map {|w| w.capitalize}.join(", ")
      end
      # make each breed into a line with potential sub breeds
      lines = data["message"].map do |(k, v)|
        if v.empty?
          "#{k.capitalize}"
        else
          "#{k.capitalize}: #{v}"
        end
      end
      # join lines to list
      list = lines.join("\n")
      return "Jag kunde inte hitta den rasen. Lista över de som finns:\n#{list}"
    else
      # uhhh something broke
      raise ApiError
    end
  rescue URI::InvalidURIError
    # swedish moment
    return "Hundarna gillar inte specialtecken!"
  rescue SocketError
    # could not connect
    return "Jag får inte tag på hundarna just nu."
  end
end

book = QuoteBook.new

token = File.read("token.txt").strip
bot = Discordrb::Bot.new(token: token, intents: [:server_messages])

bot.message(content: "!hej") do |event|
  event.respond("Hej #{event.user.name}!")
end

bot.message(content: "!hejdå") do |event|
  event.respond("Hejdå #{event.user.name}!")
end

bot.message(start_with: "!hund") do |event|
  args = event.content.split(" ")[1..]
  begin
    event.respond(dawg(args))
  rescue
    # either something on the server broke, or computer is on fire
    event.respond("Hundarna verkar trasiga just nu.")
  end
end

bot.message(start_with: "!citat ny") do |event|
  text = event.content.delete_prefix("!citat ny")
  begin
    book.add(text)
    event.respond("Sparat. Citatboken har #{book.count} citat.")
  rescue ArgumentError => error
    event.respond(error.message)
  end
end

bot.message(start_with: "!citat bort") do |event|
  num = event.content.delete_prefix("!citat bort")
  begin
    book.remove(num)
    event.respond("Borttaget. Citatboken har #{book.count} citat.")
  rescue ArgumentError => error
    event.respond(error.message)
  end
end

bot.message(content: "!citat alla") do |event|
  list = book.list
  if list.empty?
    event.respond("Citatboken är tom.")
  else
    event.respond(list)
  end
end

bot.message(content: "!citat") do |event|
  quote = book.random
  if quote.nil?
    event.respond("Citatboken är tom.")
  else
    event.respond(quote)
  end
end

bot.run
