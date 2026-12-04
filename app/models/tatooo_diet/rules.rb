module TatoooDiet
  module Rules
    TOTAL_DAYS = 7
    MAX_CHEAT_DAYS = 2
    MAX_ANGER = 100

    # 半信半疑スタート & 準備タスク・ボーナス回復値
    INITIAL_ANGER = 10
    PREP_RECOVERY = 5
    EXERCISE_RECOVERY = 8
    BENTO_RECOVERY = 6

    # 難易度別の1回未達成ペナルティ（隠し減点）
    TIER_PENALTIES = {
      easy: 6,
      normal: 4,
      hard: 3
    }.freeze

    # 初級項目の累積ペナルティ（チートデイ除く累計3回目の未達成で追加+12）
    EASY_REPEAT_THRESHOLD = 3
    EASY_REPEAT_EXTRA_PENALTY = 12

    # 10個の掟（db/schema.rb の daily_logs カラム名と完全一致）
    CHECK_ITEMS = [
      {
        key: :weighed_in,
        label: "体重を測る",
        tier: :easy,
        penalty: TIER_PENALTIES[:easy],
        warawacchi_scold: "体重計に乗るだけのことすら怠るとは、現実から目を背けておるのか？",
        marocchi_scold: "あらあら、体重計に乗るのを忘れておじゃるか？己を知らぬのは雅ではないでおじゃるよ。",
        okina_advice: "毎朝トイレの後に乗るだけじゃ。現実を数字で知ることが、すべての習慣化の始まりぞよ。"
      },
      {
        key: :ate_breakfast,
        label: "朝ごはんを食べる",
        tier: :easy,
        penalty: TIER_PENALTIES[:easy],
        warawacchi_scold: "朝を抜いては昼にドカ食いするのがオチじゃ！しっかり朝餉を摂るのじゃ。",
        marocchi_scold: "朝ごはんを抜いてしまわれたか…それでは昼に血糖値が暴れてしまうでおじゃる。",
        okina_advice: "朝食を抜くと次の食事で血糖値が急上昇し、脂肪を溜め込みやすくなるのじゃ。軽くても毎日食べるのが吉じゃぞ。"
      },
      {
        key: :ate_fermented_food,
        label: "朝に発酵食品を食べる（ヨーグルト・納豆・味噌汁など）",
        tier: :normal,
        penalty: TIER_PENALTIES[:normal],
        warawacchi_scold: "朝の発酵食品を忘れるとは抜かったな！納豆でもヨーグルトでも冷蔵庫に常備しておけ！",
        marocchi_scold: "朝に発酵食品がなかったでおじゃるか。味噌汁一杯でも立派な腸活になるでおじゃるよ。",
        okina_advice: "腸内環境が整うと代謝も便通も味方につくのじゃ。納豆・無糖ヨーグルト・味噌汁を朝の定番に据えるのじゃよ。"
      },
      {
        key: :ate_veggies_first,
        label: "野菜、きのこ、海藻から食べ始める",
        tier: :easy,
        penalty: TIER_PENALTIES[:easy],
        warawacchi_scold: "いきなり米や揚げ物に箸を伸ばしたな？最初の一口は野菜類と決まっておるぞ！",
        marocchi_scold: "おや、野菜類より先にご飯を召し上がったでおじゃるか？順番ひとつで体は変わるでおじゃるよ。",
        okina_advice: "最初に食物繊維を胃へ入れるだけで、血糖値の急上昇を抑えて脂肪をつきにくくしてくれるのじゃ。"
      },
      {
        key: :ate_two_veggies_each_meal,
        label: "毎食1品以上の野菜の副菜を食べる",
        tier: :hard,
        penalty: TIER_PENALTIES[:hard],
        warawacchi_scold: "野菜1品以上は難関じゃが、具だくさん味噌汁やミニトマトを頼れば攻略できるぞ！",
        marocchi_scold: "3食すべてで野菜の副菜1品以上はなかなか手強いでおじゃるな。カット野菜や小鉢も上手に使うでおじゃる。",
        okina_advice: "具だくさん味噌汁・もずく・ミニトマト・カット野菜も立派な1品じゃ。完璧を目指さず足し算で工夫せよ。"
      },
      {
        key: :ate_protein_each_meal,
        label: "毎食「手のひら1枚分」のたんぱく質（肉・魚・大豆製品）を食べる",
        tier: :normal,
        penalty: TIER_PENALTIES[:normal],
        warawacchi_scold: "野菜と米ばかりでたんぱく質が足らぬぞ！筋肉が落ちたら元も子もないのじゃ！",
        marocchi_scold: "たんぱく質が少し寂しかったでおじゃるな。卵や納豆、焼き魚を添えると見栄えも整うでおじゃる。",
        okina_advice: "ご飯を適量に絞る時こそ、肉・魚・卵・大豆製品でたんぱく質を補い、筋肉と基礎代謝を守ることが肝要じゃ。"
      },
      {
        key: :kept_rice_portion,
        label: "毎食ご飯の量を通常時より10%（10〜20グラム）減らす",
        tier: :hard,
        penalty: TIER_PENALTIES[:hard],
        warawacchi_scold: "ついつい盛りすぎたか、減らしすぎたか？80〜120gの黄金比を体に覚え込ませるのじゃ！",
        marocchi_scold: "ご飯の量調整は慣れるまで難しいでおじゃるな。小さめのお茶碗に盛ると満足感が増すでおじゃるよ。",
        okina_advice: "多すぎても少なすぎても続かぬのじゃ。80〜120gを小ぶりな茶碗に盛り、よく噛んで味わうと満腹中枢が働きやすいぞい。"
      },
      {
        key: :brushed_teeth_after_meals,
        label: "毎食後15分以内に歯を磨く",
        tier: :normal,
        penalty: TIER_PENALTIES[:normal],
        warawacchi_scold: "食後にダラダラしておったな？15分以内に歯を磨けば、余計な間食の誘惑を断ち切れるのじゃ！",
        marocchi_scold: "食後の歯磨きを後回しにされたでおじゃるか？お口をすっきりさせれば、余計な甘味に手が伸びぬでおじゃるよ。",
        okina_advice: "食後15分以内に口をすっきりさせることで『食事終了』の合図となり、ダラダラ食べを防げるのじゃ。なお、柑橘類や酢の物・炭酸など酸性の飲食をした時は、歯を守るため磨く前に水でしっかり口をゆすぐのが肝要ぞよ！"
      },
      {
        key: :avoided_sweet_drinks,
        label: "甘い飲み物を飲まない",
        tier: :easy,
        penalty: TIER_PENALTIES[:easy],
        warawacchi_scold: "甘い飲み物に手を出したな！？液体で糖を流し込むなど言語道断じゃ！",
        marocchi_scold: "甘い飲み物を飲んでしまわれたか…水やお茶の奥ゆかしさを思い出すでおじゃる。",
        okina_advice: "液体の糖分は噛まずに一瞬で吸収され、血糖値を急上昇させる曲者じゃ。水・お茶・無糖炭酸を相棒にせよ。"
      },
      {
        key: :kept_snacks_under_100kcal,
        label: "お菓子は1日100kcalまでにする",
        tier: :normal,
        penalty: TIER_PENALTIES[:normal],
        warawacchi_scold: "おい、その間食…100kcal超えておったじゃろう！食べる前に裏面の成分表示を見るのじゃ！",
        marocchi_scold: "お菓子をつい食べすぎてしまわれたか…小分けのお菓子を雅に嗜むのがコツでおじゃるよ。",
        okina_advice: "袋を開ける前に成分表示を見る癖をつけるのじゃ。最初から100kcal以下の個包装を用意しておくと意思に頼らず守れるぞよ。"
      }
    ].freeze

    ITEMS = CHECK_ITEMS

    def self.check_item_keys
      CHECK_ITEMS.map { |item| item[:key] }
    end

    def self.item_keys
      check_item_keys
    end

    def self.easy_keys
      CHECK_ITEMS.select { |item| item[:tier] == :easy }.map { |item| item[:key] }
    end

    def self.achieved?(daily_log, key)
      ActiveModel::Type::Boolean.new.cast(daily_log.public_send(key))
    end

    def self.missed_items(daily_log)
      return [] if daily_log.is_cheat_day?

      CHECK_ITEMS.reject { |item| achieved?(daily_log, item[:key]) }
    end

    # 未達成項目を重要度（ペナルティが高い順：初級 > 中級 > 上級）で返す
    def self.missed_items_prioritized(daily_log)
      missed_items(daily_log).sort_by { |item| -item[:penalty] }
    end

    # 当日ちょうど累計3回目の未達成に達した初級項目一覧
    def self.triggered_easy_items(daily_log, previous_logs: [])
      return [] if daily_log.is_cheat_day?

      missed_items(daily_log).select do |item|
        next false unless item[:tier] == :easy

        previous_misses = previous_logs.count do |prev|
          !prev.is_cheat_day? && !achieved?(prev, item[:key])
        end
        (previous_misses + 1) == EASY_REPEAT_THRESHOLD
      end
    end

    # 毎日の食事ペナルティ計算（チートデイは0、初級3回目で追加+12）
    def self.calculate_penalty(daily_log, previous_logs: [])
      return 0 if daily_log.is_cheat_day?

      total = missed_items(daily_log).sum { |item| item[:penalty] }
      extra = triggered_easy_items(daily_log, previous_logs: previous_logs).size * EASY_REPEAT_EXTRA_PENALTY
      total + extra
    end

    # ボーナス項目による怒り回復計算（運動 -8 / 手作り弁当 -6）
    def self.calculate_recovery(daily_log)
      recovery = 0
      recovery += EXERCISE_RECOVERY if daily_log.exercised?
      recovery += BENTO_RECOVERY if daily_log.bonus_bento?
      recovery
    end

    # 初回準備の未完了数に応じた怒りゲージの下限値
    # 0個完了 => 10 / 1個完了 => 5 / 2個完了 => 0
    def self.anger_floor(uncompleted_prep_count:)
      (uncompleted_prep_count.to_i * PREP_RECOVERY).clamp(0, INITIAL_ANGER)
    end

    # 日次報告（ペナルティ＋ボーナス回復）反映後の怒りスコアを計算
    def self.next_anger_score(current_anger:, penalty:, recovery:, uncompleted_prep_count:)
      floor = anger_floor(uncompleted_prep_count: uncompleted_prep_count)
      raw_score = current_anger.to_i + penalty.to_i - recovery.to_i

      # すでに下限を下回っているケースでも、回復によって数値が増えないようガード
      effective_floor = [floor, current_anger.to_i].min
      raw_score.clamp(effective_floor, MAX_ANGER)
    end
  end
end