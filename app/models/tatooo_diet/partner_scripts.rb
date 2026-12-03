module TatoooDiet
  class PartnerScripts
    PARTNER_META = {
      "warawacchi" => {
        name: "わらわっち",
        title: "麗しき平安の姫君",
        intro_quote: "わらわを本気にさせてみよ！",
        accent_border: "border-pink-400/70",
        badge_bg: "bg-pink-900/80 text-pink-100 border-pink-300/60"
      },
      "marocchi" => {
        name: "まろっち",
        title: "雅なる平安の貴公子",
        intro_quote: "まろと雅な7日間を過ごそうでおじゃる",
        accent_border: "border-purple-400/70",
        badge_bg: "bg-purple-900/80 text-purple-100 border-purple-300/60"
      }
    }.freeze

    def self.meta(partner)
      PARTNER_META.fetch(partner.to_s)
    end

    # 本日未報告時のセリフ（現在の怒りレベルに応じて変化）
    def self.prompt_speech(challenge)
      case challenge.partner.to_s
      when "warawacchi"
        case challenge.anger_level
        when :angry
          "…次サボったら、わらわは本当に都へ帰るからな。覚悟して本日の活動を報告せよ！"
        when :warning
          "むっ、少し気が緩んでおらぬか？本日の活動を正直に報告せよ。サボっておったら承知せぬぞ…！"
        else
          "#{challenge.display_day_number}日目の修行じゃな。翁の教えを守れたか、本日の活動を報告せよ！"
        end
      else
        case challenge.anger_level
        when :angry
          "まろの堪忍袋の緒も、もう限界でおじゃるよ…。本日の報告、誠実に聞かせてもらおうか。"
        when :warning
          "おやおや、少し掟が疎かになっておらぬか？本日の活動、洗いざらい報告するでおじゃる。"
        else
          "#{challenge.display_day_number}日目でおじゃるな。今日も雅に掟を守れたか、まろに報告してみよ！"
        end
      end
    end

    # 報告送信後のメイン反応セリフ
    def self.result_speech(challenge, daily_log)
      partner = challenge.partner.to_s
      exercised = daily_log.exercised?
      bento = daily_log.bonus_bento?

      if daily_log.is_cheat_day?
        return cheat_day_speech(partner, exercised, bento)
      end

      if daily_log.penalty_points.zero?
        return perfect_speech(partner, exercised, bento)
      end

      if (exercised || bento) && daily_log.anger_score_after < daily_log.anger_score_before
        return recovered_speech(partner, exercised, bento)
      end

      scold_by_level(partner, challenge.anger_level, bento: bento)
    end

    # 初回タスク「料理用の秤を買う」達成時のセリフ
    def self.scale_completed_speech(partner)
      if partner.to_s == "warawacchi"
        "ほう、料理用の秤を手に入れたか！これでご飯の計量も抜かりなくできるな。見直したぞ！"
      else
        "おお、料理用の秤を揃えたでおじゃるか！道具から整える姿勢、まことに雅で素晴らしいぞ。"
      end
    end

    # ゲームオーバー（帰宅）時の置き手紙
    def self.farewell_letter(challenge)
      partner = challenge.partner.to_s

      if challenge.failed_missed?
        if partner == "warawacchi"
          "一日でも報告を怠るとは、わらわとの約束を軽んじた証じゃ。\n" \
          "音沙汰なき者の傍に留まる義理はないゆえ、都へ帰らせてもらう。\n" \
          "真に痩せる覚悟が定まった折に、また出直してまいれ。 ―― わらわっち"
        else
          "一日でも報告を忘れるとは、まろとの雅な約束を反故にしたも同然でおじゃる。\n" \
          "待ちぼうけは性に合わぬゆえ、これにて都へ帰らせていただく。\n" \
          "再び志を立て直したならば、またまろを呼びたまえ。 ―― まろっち"
        end
      else
        if partner == "warawacchi"
          "これほどまでに翁の教えを疎かにするとは、わらわも呆れ果てたわ！\n" \
          "これ以上見ておれぬゆえ、都へ帰らせてもらうぞ。\n" \
          "まずは『体重・朝食・甘い飲み物を断つ』基本の三つから心を入れ替えて出直してまいれ。 ―― わらわっち"
        else
          "残念ながら、まろの堪忍袋もここまででおじゃる。\n" \
          "翁の教えは無理難題ではなく、日々の小さな積み重ねにこそ意味があるのじゃぞ。\n" \
          "心を整え、また一から出直してくるのを待っておる。 ―― まろっち"
        end
      end
    end

    # 7日間クリア時のお祝いメッセージ
    def self.clear_speech(partner)
      if partner.to_s == "warawacchi"
        "見事じゃ！7日間のTatooo式ダイエット、最後まで立派にやり遂げたな！\n" \
        "最初は少し心配しておったが、そなたの努力は本物じゃ。わらわも誇らしいぞ！"
      else
        "あっぱれでおじゃる！7日間の修行、見事に完走いたしたな！\n" \
        "この7日で身につけた食事の型は一生の宝。まろも心から祝福するでおじゃるよ！"
      end
    end

    private_class_method def self.cheat_day_speech(partner, exercised, bento)
      if partner == "warawacchi"
        base = "ほほう、本日はチートデイじゃな！たまの息抜きも続ける秘訣と翁が認めておる。存分に楽しむがよい！"
        if exercised && bento
          "#{base} しかも運動に手作り弁当までこなすとは…感心じゃ、わらわの機嫌もすっかり良くなったぞ！"
        elsif exercised
          "#{base} しかも運動までこなすとは…感心じゃ、わらわの機嫌もすっかり良くなったぞ！"
        elsif bento
          "#{base} それでいて昼は手作り弁当にしたのか！自炊の心がけ、見事じゃな！"
        else
          base
        end
      else
        base = "本日はチートデイでおじゃるな！心の余白を持つことも長く続ける極意。今日は減点なしで許してやろう！"
        if exercised && bento
          "#{base} なんと運動に手作り弁当までとは！まろも大満足でおじゃるよ！"
        elsif exercised
          "#{base} なんと運動までしたのか！まろもご満悦でおじゃるよ！"
        elsif bento
          "#{base} それでいて昼は手作り弁当とは！雅な自炊の心意気、あっぱれでおじゃるよ！"
        else
          base
        end
      end
    end

    private_class_method def self.perfect_speech(partner, exercised, bento)
      if partner == "warawacchi"
        extra =
          if exercised && bento
            "さらに運動も手作り弁当もやり遂げるとは完璧過ぎるわ！"
          elsif exercised
            "さらに運動までやり遂げるとは完璧過ぎるわ！"
          elsif bento
            "さらに昼に手作り弁当まで拵えるとは見事じゃ！"
          else
            "すべての掟を守り抜くとは見事じゃ！"
          end
        "ふふん、#{extra} わらわ、そなたのこと少し見直したぞ…！"
      else
        extra =
          if exercised && bento
            "運動に手作り弁当まで加わるとは非の打ち所がないでおじゃる！"
          elsif exercised
            "運動まで加わるとは非の打ち所がないでおじゃる！"
          elsif bento
            "昼に手作り弁当まで用意するとは、まことに雅なあっぱれぶりじゃ！"
          else
            "十の掟をすべて達成とはあっぱれじゃ！"
          end
        "素晴らしい、#{extra} この調子で明日も雅に参ろうぞ！"
      end
    end

    private_class_method def self.recovered_speech(partner, exercised, bento)
      if partner == "warawacchi"
        if exercised && bento
          "むう、食事に少し抜けはあったが…運動と手作り弁当でしっかり取り返してきたな！その努力、わらわは高く評価してやろう。"
        elsif exercised
          "むう、食事に少し抜けはあったが…運動でしっかり取り返してきたな！その心意気、わらわは評価してやろう。"
        else
          "むう、食事に少し抜けはあったが…昼を手作り弁当にした自炊の努力で取り返したな！その心意気、わらわは評価してやろう。"
        end
      else
        if exercised && bento
          "食事には些か課題が残ったが、運動と手作り弁当の努力で見事に巻き返したでおじゃるな！まろの機嫌も直ったぞ。"
        elsif exercised
          "食事には些か課題が残ったが、運動の努力で見事に巻き返したでおじゃるな！まろの機嫌も直ったぞ。"
        else
          "食事には些か課題が残ったが、昼に手作り弁当を用意した心意気で見事に巻き返したでおじゃるな！まろの機嫌も直ったぞ。"
        end
      end
    end

    private_class_method def self.scold_by_level(partner, anger_level, bento: false)
      if partner == "warawacchi"
        case anger_level
        when :angry
          if bento
            "なんという体たらくじゃ！手作り弁当の努力だけは認めるが、わらわの怒りもいよいよ限界に近いぞ…！明日は必ず気を引き締めよ！"
          else
            "なんという体たらくじゃ！わらわの怒りもいよいよ限界に近いぞ…！明日は必ず気を引き締めよ！"
          end
        when :warning
          if bento
            "むむっ、いくつか掟が抜けておるぞ！昼を手作り弁当にしたのは感心じゃが、翁の教えをよく聞き、明日はもっと丁寧に食事と向き合うのじゃ。"
          else
            "むむっ、いくつか掟が抜けておるぞ！翁の教えをよく聞き、明日はもっと丁寧に食事と向き合うのじゃ。"
          end
        else
          if bento
            "まあ、概ねよく頑張っておるな。手作り弁当の心意気も見事じゃ！抜けてしまった項目は明日意識すればよい。翁の助言も聞いておくのじゃぞ。"
          else
            "まあ、概ねよく頑張っておるな。抜けてしまった項目は明日意識すればよい。翁の助言も聞いておくのじゃぞ。"
          end
        end
      else
        case anger_level
        when :angry
          if bento
            "むう…手作り弁当の努力は汲み取るが、これは看過できぬでおじゃるな。まろが帰ってしまう前に、明日は心を入れ替えて励むのじゃぞ！"
          else
            "むう…これは看過できぬでおじゃるな。まろが帰ってしまう前に、明日は心を入れ替えて励むのじゃぞ！"
          end
        when :warning
          if bento
            "おやおや、掟に綻びが見えておるぞ。手作り弁当を用意した点は立派でおじゃるが、翁の助言に耳を傾け、明日は立て直すでおじゃる。"
          else
            "おやおや、掟に綻びが見えておるぞ。翁の助言に耳を傾け、明日は立て直すでおじゃる。"
          end
        else
          if bento
            "ふむ、おおむね上出来でおじゃるな。昼の手作り弁当も実に雅じゃ！やり残した項目は明日の課題として、翁の教えを心に留めておけよ。"
          else
            "ふむ、おおむね上出来でおじゃるな。やり残した項目は明日の課題として、翁の教えを心に留めておけよ。"
          end
        end
      end
    end
  end
end