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
    meta = challenge.partner_meta
    bento_count = challenge.daily_logs.where(bonus_bento: true).count
    exercise_count = challenge.daily_logs.where(exercised: true).count

    text = <<~TEXT.chomp
      【祝・7日間完走！】
      #{meta[:name]}と共に「Tatooo式ダイエット」の7日間修行を達成しました！
      特製「見守りスマホ壁紙」もゲット🎁
    TEXT

    # ローカル環境でもリンク動作を確認したい場合は、本番URLをフォールバックに指定可能
    share_url =
    if Rails.env.production?
      root_url(cleared: challenge.partner)
    else
      "https://warawacchi-marocchi.onrender.com/?cleared=#{challenge.partner}"
    end

    params = {
      text: text,
      url: share_url,
      hashtags: "Tatooo式ダイエット,わらわっちまろっち"
    }

    query = params.map { |k, v| "#{k}=#{ERB::Util.url_encode(v)}" }.join("&")
    "https://x.com/intent/post?#{query}"
  end
end