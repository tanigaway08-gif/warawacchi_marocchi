module TatoooDiet
  class Rules
    TOTAL_DAYS        = 7
    MAX_ANGER         = 100
    MAX_CHEAT_DAYS    = 2
    EXERCISE_RECOVERY = 15

    # 画面上には :label のみ表示し、:penalty は一切表示しない
    CHECK_ITEMS = [
      {
        key: :weighed_in,
        label: "体重を測る",
        penalty: 15,
        okina_advice: "まずは毎日体重計に乗ることからじゃ！己の現在地を知らねば、痩せる道筋も見えてこぬぞよ。",
        warawacchi_scold: "体重を測るだけのことすら怠るとは…現実から目を背けておるのではないか？",
        marocchi_scold: "おや、体重計に乗るのを忘れたのか？己を知ることこそ雅な修行の第一歩でおじゃるぞ。"
      },
      {
        key: :ate_breakfast,
        label: "朝ごはんを食べる",
        penalty: 15,
        okina_advice: "朝食を抜くと体が飢餓と勘違いし、昼の糖を脂肪として溜め込みやすくなるのじゃ。一口でも食べるべし！",
        warawacchi_scold: "特に朝ごはんを抜くとは言語道断と翁が申しておる！朝から代謝の火を灯すのじゃ！",
        marocchi_scold: "朝餉を抜いては体内時計が乱れてしまうでおじゃる。明朝は必ず口にするのじゃぞ。"
      },
      {
        key: :ate_two_veggies_each_meal,
        label: "朝昼晩それぞれで2品の野菜を食べる",
        penalty: 5,
        okina_advice: "毎食2品の野菜はビタミン・ミネラルと食物繊維の宝庫じゃ。具だくさん味噌汁やカット野菜もうまく使うのじゃぞ。",
        warawacchi_scold: "毎食2品の野菜はたしかに手間じゃが、美しき体を作る礎じゃ。次は小鉢をもう一品足してみよ。",
        marocchi_scold: "野菜を2品揃えるのは些か骨が折れるでおじゃるな。されど彩り豊かな食卓こそ痩せ体質への近道よ。"
      },
      {
        key: :ate_veggies_first,
        label: "野菜から食べ始める",
        penalty: 10,
        okina_advice: "野菜の食物繊維を先に胃へ届けることで、食後血糖値の急上昇と脂肪蓄積を穏やかに抑えられるのじゃ！",
        warawacchi_scold: "野菜から食べぬと血糖値が跳ね上がってしまうと翁が言っておる！まずは箸を野菜へ伸ばすのじゃ！",
        marocchi_scold: "おや、主食から手をつけてしまったか？野菜から食べねば血糖値が急上昇してしまうでおじゃるよ。"
      },
      {
        key: :measured_rice,
        label: "朝昼晩それぞれでご飯の量を測る",
        penalty: 10,
        okina_advice: "目分量ほど当てにならぬものはないのじゃ。毎食きちんと秤に乗せる習慣が、食べ過ぎを自然と防いでくれるぞよ。",
        warawacchi_scold: "ご飯を測らず勘で盛るとは感心せぬな。せっかくの秤、毎食きちんと使わねば宝の持ち腐れじゃ！",
        marocchi_scold: "目分量では知らぬ間に盛り過ぎてしまうもの。毎食きちんと測る几帳面さが大切でおじゃる。"
      },
      {
        key: :kept_rice_portion,
        label: "ご飯の量を80〜120グラムにする",
        penalty: 5,
        okina_advice: "糖質は抜き過ぎても代謝が落ち、多過ぎても脂肪になる。80〜120gの適量に体を慣らしていくのが極意じゃ！",
        warawacchi_scold: "ご飯を80〜120gに収めるのは慣れるまで難しいものじゃな。よく噛んで満足感を高める工夫をせよ。",
        marocchi_scold: "ご飯の量を80〜120gに整えるのは至難の業でおじゃるな。少しずつ適量の感覚を掴んでいこうぞ。"
      },
      {
        key: :avoided_sweet_drinks,
        label: "市販の清涼飲料水を飲まない",
        penalty: 15,
        okina_advice: "甘い清涼飲料水は噛まずに大量の糖を流し込む落とし穴じゃ。喉が渇いたら水かお茶を選ぶだけで大違いぞよ！",
        warawacchi_scold: "市販の甘い飲み物に手を出したのか！？噛まずに糖を摂るなど、ダイエットの大敵と翁が申しておるぞ！",
        marocchi_scold: "なんと、甘い清涼飲料水を飲んでしまったでおじゃるか！喉の渇きは清らかな水かお茶で潤すのじゃ。"
      },
      {
        key: :ate_fermented_food,
        label: "朝に発酵食品を食べる（ヨーグルト・納豆・味噌汁など）",
        penalty: 10,
        okina_advice: "朝の納豆・ヨーグルト・味噌汁は腸内環境を整え、便通と巡りを良くする名脇役じゃ。冷蔵庫に常備しておくと楽ぞ！",
        warawacchi_scold: "朝の発酵食品を忘れるとは惜しいのう。腸を整えてこそ内側から美しく痩せられるのじゃぞ。",
        marocchi_scold: "朝の納豆やヨーグルト、味噌汁を添えるだけで腸の調子がまるで違うでおじゃる。明朝は忘れずにな。"
      },
      {
        key: :kept_snacks_under_100kcal,
        label: "お菓子は100kcalまでにする",
        penalty: 10,
        okina_advice: "お菓子は完全禁止にせず100kcalまで楽しむのが続けるコツじゃ。裏面の栄養成分表示を見る癖をつけるのじゃよ！",
        warawacchi_scold: "お菓子の食べ過ぎは禁物じゃ！100kcalの掟を破っては、せっかくの努力が水の泡になりかねぬぞ。",
        marocchi_scold: "つい甘味が進んでしまったでおじゃるか？100kcal以内なら許してやろう、と翁も申しておるゆえ節度を守れよ。"
      },
      {
        key: :ate_homemade_lunch,
        label: "昼ごはんは手作り弁当を食べる",
        penalty: 5,
        okina_advice: "手作り弁当は油や塩分、ご飯量を自分で調整できる最強の武器じゃ。無理のない範囲で前日の残り物を詰めるだけでも立派ぞ！",
        warawacchi_scold: "昼の手作り弁当は手間がかかるゆえ今日は大目に見てやるが、自分で作れば余計な脂質を防げるのじゃぞ。",
        marocchi_scold: "昼餉を手作り弁当にするのはなかなか大変でおじゃるな。できそうな日だけでも挑んでみるがよい。"
      }
    ].freeze

    def self.check_item_keys
      CHECK_ITEMS.map { |item| item[:key] }
    end

    def self.calculate_penalty(daily_log)
      return 0 if daily_log.is_cheat_day?

      CHECK_ITEMS.sum do |item|
        daily_log.public_send(item[:key]) ? 0 : item[:penalty]
      end
    end

    # 未達成項目を「隠し減点が大きい順（重要な順）」で返す
    def self.missed_items_prioritized(daily_log)
      return [] if daily_log.is_cheat_day?

      CHECK_ITEMS
        .reject { |item| daily_log.public_send(item[:key]) }
        .sort_by { |item| -item[:penalty] }
    end
  end
end