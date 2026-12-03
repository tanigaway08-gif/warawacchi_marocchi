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
    asset_name =
      case params[:cleared]
      when "warawacchi"
        "pixel/warawacchi_clear.png"
      when "marocchi"
        "pixel/marocchi_clear.png"
      else
        # 専用のトップ用OGP画像（1200x630px）を置いたら "ogp.png" に変更可能
        "pixel/warawacchi_clear.png"
      end

    image_url(asset_name)
  end
end