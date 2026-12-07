require "discordrb"
require "net/http"
require "json"

# empty struct for simpler error handling
class ApiError < Exception
end

token = File.read("token.txt").strip
bot = Discordrb::Bot.new(token: token, intents: [:server_messages])

bot.message(content: "!hej") do |event|
  event.respond("Hej #{event.user.name}!")
end

bot.message(content: "!hejdå") do |event|
  event.respond("Hejdå #{event.user.name}!")
end

bot.message(start_with: "!hund") do |event|
  # default to random
  url = "https://dog.ceo/api/breeds/image/random"

  # parse potential arguments
  args = event.content.split(" ")
  if args.length >= 3
    # get specific breed & sub breed
    url = "https://dog.ceo/api/breed/#{args[1]}/#{args[2]}/images/random"
  elsif args.length == 2
    # get specific breed
    url = "https://dog.ceo/api/breed/#{args[1]}/images/random"
  end

  # exec request
  begin
    body = Net::HTTP.get(URI(url))
    data = JSON.parse(body)

    if data["status"] == "success"
      event.respond(data["message"])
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
      event.respond("Jag kunde inte hitta den rasen. Lista över de som finns:\n#{list}")
    else
      # uhhh something broke
      raise ApiError
    end
  rescue URI::InvalidURIError
    # swedish moment
    event.respond("Hundarna gillar inte specialtecken!")
  rescue ApiError, JSON::ParserError
    # something on the server broke, aint my fault
    event.respond("Hundarna verkar trasiga just nu.")
  rescue SocketError
    # could not connect
    event.respond("Jag får inte tag på hundarna just nu.")
  end
end

bot.run
