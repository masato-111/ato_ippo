module IconHelper
  # 24×24の線画アイコン。増やすときはここにパスを足す
  ICONS = {
    home:        "M3 11l9-7 9 7M6 9.5V20h12V9.5",
    search:      "M11 4a7 7 0 1 0 0 14a7 7 0 0 0 0-14M16 16l5 5",
    board:       "M4 5h16v11H11l-5 4v-4H4z",
    user:        "M12 4a4 4 0 1 0 0 8a4 4 0 0 0 0-8M4 21c0-4 3.5-6 8-6s8 2 8 6",
    add:         "M12 4v16M4 12h16",
    admin:       "M12 3l8 3v6c0 5-3.500 8-8 9c-4.500-1-8-4-8-9V6zM8.500 12l2.500 2.500 4.500-5",
    host:        "M12 20S4 15 4 9.500a4 4 0 0 1 8-1.500a4 4 0 0 1 8 1.500C20 15 12 20 12 20",
    science:     "M12 6.500a5.500 5.500 0 1 0 0 11a5.500 5.500 0 0 0 0-11M2.500 16.500a10.500 3 -25 1 0 19-9a10.500 3 -25 1 0-19 9",
    programming: "M8 7l-5 5 5 5M16 7l5 5-5 5M13.500 5l-3 14",
    study:       "M12 6c-2-1.500-5-2-9-2v14c4 0 7 .5 9 2c2-1.500 5-2 9-2V4c-4 0-7 .5-9 2zM12 6v14",
    language:    "M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M3 12h18M12 3c-5 5-5 13 0 18M12 3c5 5 5 13 0 18",
    career:      "M8 5a3 3 0 1 0 0 6a3 3 0 0 0 0-6M2 19c0-3 2.500-5 6-5s6 2 6 5M16 6a2.500 2.500 0 1 1 0 5M17 14c3 0 5 1.800 5 4.500",
    work:        "M3 8h18v12H3zM9 8V4h6v4M3 13h18",
    other:       "M12 3v6M12 15v6M3 12h6M15 12h6"
  }.freeze

  def icon(name)
    tag.svg(tag.path(d: ICONS.fetch(name.to_sym)), viewBox: "0 0 24 24", class: "icon", "aria-hidden": true)
  end
end
