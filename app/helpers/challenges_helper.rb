module ChallengesHelper
  def anger_bar_color_class(score)
    if score >= 65
      "bg-gradient-to-r from-red-700 via-red-500 to-rose-400"
    elsif score >= 30
      "bg-gradient-to-r from-amber-600 via-orange-500 to-red-500"
    else
      "bg-gradient-to-r from-emerald-600 via-amber-500 to-amber-400"
    end
  end

  def x_share_url_for_clear(challenge)
    partner_name = challenge.partner_meta[:name]
    text = "【感状】#{partner_name}＆翁トイプードルと共に、管理栄養士考案『Tatooo式ダイエット』7日間を完走しました！🎉\n" \
           "#Tatooo式ダイエット #わらわっちまろっち"
    "https://twitter.com/intent/tweet?text=#{ERB::Util.url_encode(text)}&url=#{ERB::Util.url_encode(root_url)}"
  end
end