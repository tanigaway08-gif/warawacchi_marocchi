module ApplicationHelper
  def ogp_title
    case params[:cleared]
    when "warawacchi"
      "【祝・7日間完走】わらわっちとTatooo式ダイエットを達成！"
    when "marocchi"
      "【祝・7日間完走】まろっちとTatooo式ダイエットを達成！"
    else
      "わらわっち ＆ まろっち 7日間習慣化修行｜Tatooo式ダイエット"
    end
  end

  def ogp_description
    "管理栄養士考案「Tatooo式ダイエット」を平安キャラ＆翁トイプードルと一緒に7日間で習慣化！ログイン不要・完全無料で挑戦できます。"
  end

  def ogp_image_url
    case params[:cleared]
    when "warawacchi", "marocchi"
      image_url("ogp_clear.jpg")
    else
      image_url("ogp.jpg")
    end
  end
end