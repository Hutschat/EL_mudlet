-- Erzeugt von tools/karte_mittwelt.py, nicht von Hand aendern.
-- Anfaengergebiet Mittwelt: Park, Waeldchen, Entenweiler, Weizenfeld, Vogthaus.
EL.karte = {
  area = "Mittwelt",
  rooms = {
    { num = 80683218, name = "Ein Weg durch Entenweiler", x = 0, y = 0, z = 0, exits = { ["sueden"] = 105929251, ["suedosten"] = 21746496, ["westen"] = 7011963 } }, -- entenweiler/room/[+00+00+00:O]
    { num = 105929251, name = "Die Muehle", x = 0, y = -1, z = 0, exits = { ["norden"] = 80683218 } }, -- entenweiler/room/[+00-01+00:I]
    { num = 41872397, name = "Das Gasthaus \"Zum zerbrochenen Humpen\"", x = 1, y = 0, z = 0, exits = { ["sueden"] = 21746496 } }, -- entenweiler/room/[+01+00+00:I]
    { num = 21746496, name = "Dorfplatz in Entenweiler", x = 1, y = -1, z = 0, exits = { ["norden"] = 41872397, ["nordwesten"] = 80683218, ["osten"] = 211068324, ["sueden"] = 232286059 } }, -- entenweiler/room/[+01-01+00:O]
    { num = 232286059, name = "Die Schreinerei", x = 1, y = -2, z = 0, exits = { ["norden"] = 21746496 } }, -- entenweiler/room/[+01-02+00:I]
    { num = 83315779, name = "Die Schmiede", x = 2, y = 0, z = 0, exits = { ["sueden"] = 211068324 } }, -- entenweiler/room/[+02+00+00:I]
    { num = 211068324, name = "Die Dorfeiche von Entenweiler", x = 2, y = -1, z = 0, exits = { ["norden"] = 83315779, ["osten"] = 222370799, ["sueden"] = 84787700, ["suedosten"] = 217760922, ["westen"] = 21746496 } }, -- entenweiler/room/[+02-01+00:O]
    { num = 84787700, name = "Krempels Kram", x = 2, y = -2, z = 0, exits = { ["norden"] = 211068324, ["oben"] = 252913088 } }, -- entenweiler/room/[+02-02+00:I]
    { num = 252913088, name = "Die Post von Entenweiler", x = 2, y = -2, z = 1, exits = { ["unten"] = 84787700 } }, -- entenweiler/room/[+02-02+01:I]
    { num = 217760922, name = "Ein Feldweg in Mittwelt", x = 3, y = -2, z = 0, exits = { ["nordwesten"] = 211068324, ["osten"] = 156100471 } }, -- entenweiler/room/[+03-02+00:O]
    { num = 156100471, name = "Ein Feldweg in Mittwelt", x = 4, y = -2, z = 0, exits = { ["osten"] = 122862520, ["westen"] = 217760922 } }, -- entenweiler/room/[+04-02+00:O]
    { num = 122862520, name = "Ein Feldweg in Mittwelt", x = 5, y = -2, z = 0, exits = { ["osten"] = 19497730, ["sueden"] = 185740569, ["westen"] = 156100471 } }, -- entenweiler/room/[+05-02+00:O]
    { num = 19497730, name = "Ein Feldweg in Mittwelt", x = 6, y = -2, z = 0, exits = { ["osten"] = 145893684, ["westen"] = 122862520 } }, -- entenweiler/room/[+06-02+00:O]
    { num = 145893684, name = "Ein Feldweg in Mittwelt", x = 7, y = -2, z = 0, exits = { ["nordosten"] = 139566894, ["westen"] = 19497730 } }, -- entenweiler/room/[+07-02+00:O]
    { num = 7011963, name = "Bruecke ueber den Entenbach", x = -1, y = 0, z = 0, exits = { ["osten"] = 80683218, ["westen"] = 184501319 } }, -- entenweiler/room/[-01+00+00:O]
    { num = 184501319, name = "Ein Weg durch Entenweiler", x = -2, y = 0, z = 0, exits = { ["norden"] = 234542338, ["osten"] = 7011963, ["sueden"] = 44228674, ["suedwesten"] = 166506379 } }, -- entenweiler/room/[-02+00+00:O]
    { num = 44228674, name = "Ein Trampelpfad", x = -2, y = -1, z = 0, exits = { ["norden"] = 184501319, ["sueden"] = 226783026 } }, -- entenweiler/room/[-02-01+00:O]
    { num = 226783026, name = "Auf der Kuhwiese", x = -2, y = -2, z = 0, exits = { ["norden"] = 44228674, ["sueden"] = 232252608 } }, -- entenweiler/room/[-02-02+00:O]
    { num = 232252608, name = "Wiese am Bach", x = -2, y = -3, z = 0, exits = { ["norden"] = 226783026, ["suedwesten"] = 73146333 } }, -- entenweiler/room/[-02-03+00:O]
    { num = 55967049, name = "Am Muehlbach", x = -2, y = -5, z = 0, exits = { ["nordwesten"] = 73146333, ["sueden"] = 214398400 } }, -- entenweiler/room/[-02-05+00:O]
    { num = 214398400, name = "Am Gatter", x = -2, y = -6, z = 0, exits = { ["norden"] = 55967049 } }, -- entenweiler/room/[-02-06+00:O]
    { num = 29717131, name = "Scheune vom Mompelhof", x = -3, y = 1, z = 0, exits = { ["suedwesten"] = 79595091 } }, -- entenweiler/room/[-03+01+00:I]
    { num = 166506379, name = "Ein Weg durch Entenweiler", x = -3, y = -1, z = 0, exits = { ["nordosten"] = 184501319, ["westen"] = 79595091 } }, -- entenweiler/room/[-03-01+00:O]
    { num = 73146333, name = "Am Fuss des Huegels", x = -3, y = -4, z = 0, exits = { ["nordosten"] = 232252608, ["suedosten"] = 55967049, ["suedwesten"] = 202080838, ["suedwestoben"] = 202080838 } }, -- entenweiler/room/[-03-04+00:O]
    { num = 79595091, name = "Der Mompelhof", x = -4, y = -1, z = 0, exits = { ["nordosten"] = 29717131, ["nordwesten"] = 215526721, ["osten"] = 166506379, ["westen"] = 149066578 } }, -- entenweiler/room/[-04-01+00:O]
    { num = 202080838, name = "Auf dem Huegel", x = -4, y = -5, z = 0, exits = { ["nordosten"] = 73146333, ["nordostunten"] = 73146333 } }, -- entenweiler/room/[-04-05+00:O]
    { num = 215526721, name = "Im Stall", x = -5, y = 0, z = 0, exits = { ["suedosten"] = 79595091, ["westen"] = 235154822 } }, -- entenweiler/room/[-05+00+00:I]
    { num = 149066578, name = "Haus der Mompels", x = -5, y = -1, z = 0, exits = { ["oben"] = 235051200, ["osten"] = 79595091, ["sueden"] = 187959391, ["westen"] = 173883710 } }, -- entenweiler/room/[-05-01+00:I]
    { num = 235051200, name = "Die Kammer der Magd", x = -5, y = -1, z = 1, exits = { ["unten"] = 149066578 } }, -- entenweiler/room/[-05-01+01:I]
    { num = 187959391, name = "Im Klo des Bauernhauses", x = -5, y = -2, z = 0, exits = { ["norden"] = 149066578 } }, -- entenweiler/room/[-05-02+00:I]
    { num = 184885137, name = "Das Ende des Flurs", x = -5, y = -3, z = 0, exits = { ["westen"] = 104552223 } }, -- entenweiler/room/[-05-03+00:I]
    { num = 235154822, name = "Im Schweinepferch", x = -6, y = 0, z = 0, exits = { ["osten"] = 215526721 } }, -- entenweiler/room/[-06+00+00:O]
    { num = 173883710, name = "Die Wohnkueche des Bauernhauses", x = -6, y = -1, z = 0, exits = { ["osten"] = 149066578, ["sueden"] = 58034967 } }, -- entenweiler/room/[-06-01+00:I]
    { num = 58034967, name = "In einem kleinen Flur", x = -6, y = -2, z = 0, exits = { ["norden"] = 173883710, ["sueden"] = 104552223, ["westen"] = 3319533 } }, -- entenweiler/room/[-06-02+00:I]
    { num = 104552223, name = "In einem kleinen Flur", x = -6, y = -3, z = 0, exits = { ["norden"] = 58034967, ["osten"] = 184885137, ["westen"] = 162001983 } }, -- entenweiler/room/[-06-03+00:I]
    { num = 3319533, name = "Im Schlafzimmer des Bauernhauses", x = -7, y = -2, z = 0, exits = { ["osten"] = 58034967 } }, -- entenweiler/room/[-07-02+00:I]
    { num = 162001983, name = "Henriettes Kammer", x = -7, y = -3, z = 0, exits = { ["osten"] = 104552223 } }, -- entenweiler/room/[-07-03+00:I]
    { num = 111522266, name = "In einer gemuetlichen Laube", x = 5, y = 2, z = 0, exits = { ["osten"] = 134351456 } }, -- park/room/park_00
    { num = 134351456, name = "In einem Park", x = 6, y = 2, z = 0, exits = { ["osten"] = 238273790, ["westen"] = 111522266 } }, -- park/room/park_01
    { num = 238273790, name = "In einem Park", x = 7, y = 2, z = 0, exits = { ["osten"] = 145692207, ["westen"] = 134351456 } }, -- park/room/park_02
    { num = 145692207, name = "In einem Park", x = 8, y = 2, z = 0, exits = { ["sueden"] = 30271524, ["westen"] = 238273790 } }, -- park/room/park_03
    { num = 128033554, name = "In einem Park", x = 5, y = 1, z = 0, exits = { ["osten"] = 258185653, ["sueden"] = 94547348 } }, -- park/room/park_04
    { num = 258185653, name = "In einem Park", x = 6, y = 1, z = 0, exits = { ["osten"] = 254962838, ["westen"] = 128033554 } }, -- park/room/park_05
    { num = 254962838, name = "In einem Park", x = 7, y = 1, z = 0, exits = { ["osten"] = 30271524, ["westen"] = 258185653 } }, -- park/room/park_06
    { num = 30271524, name = "In einem Park", x = 8, y = 1, z = 0, exits = { ["norden"] = 145692207, ["westen"] = 254962838 } }, -- park/room/park_07
    { num = 94547348, name = "In einem Park", x = 5, y = 0, z = 0, exits = { ["norden"] = 128033554, ["osten"] = 242391086 } }, -- park/room/park_08
    { num = 242391086, name = "In einem Laden", x = 6, y = 0, z = 0, exits = { ["osten"] = 134728879, ["westen"] = 94547348 } }, -- park/room/park_09
    { num = 134728879, name = "Die Park-Post", x = 7, y = 0, z = 0, exits = { ["osten"] = 230409055, ["westen"] = 242391086 } }, -- park/room/park_10
    { num = 230409055, name = "Ein Kassenraum", x = 8, y = 0, z = 0, exits = { ["sueden"] = 139566894, ["westen"] = 134728879 } }, -- park/room/park_11
    { num = 128210621, name = "Die Küche des Vogthauses", x = -1, y = 4, z = 0, exits = { ["westen"] = 221350473 } }, -- vogtei/room/[-01+04+00:I]
    { num = 234542338, name = "Ein Weg am Ententeich", x = -2, y = 1, z = 0, exits = { ["norden"] = 37738698, ["sueden"] = 184501319 } }, -- vogtei/room/[-02+01+00:O]
    { num = 37738698, name = "Unter den Weiden", x = -2, y = 2, z = 0, exits = { ["norden"] = 70749488, ["sueden"] = 234542338 } }, -- vogtei/room/[-02+02+00:O]
    { num = 70749488, name = "Vor dem Vogthaus", x = -2, y = 3, z = 0, exits = { ["norden"] = 221350473, ["sueden"] = 37738698 } }, -- vogtei/room/[-02+03+00:O]
    { num = 221350473, name = "In der Diele des Vogthauses", x = -2, y = 4, z = 0, exits = { ["norden"] = 108183742, ["oben"] = 54817483, ["osten"] = 128210621, ["sueden"] = 70749488, ["unten"] = 220582239, ["westen"] = 95119360 } }, -- vogtei/room/[-02+04+00:I]
    { num = 54817483, name = "Die Schlafkammer des Vogts", x = -2, y = 4, z = 1, exits = { ["unten"] = 221350473 } }, -- vogtei/room/[-02+04+01:I]
    { num = 220582239, name = "Im Keller des Vogthauses", x = -2, y = 4, z = -1, exits = { ["oben"] = 221350473 } }, -- vogtei/room/[-02+04-01:I]
    { num = 108183742, name = "Die Wohnstube des Vogts", x = -2, y = 5, z = 0, exits = { ["sueden"] = 221350473 } }, -- vogtei/room/[-02+05+00:I]
    { num = 95119360, name = "Die Amtsstube des Vogts", x = -3, y = 4, z = 0, exits = { ["osten"] = 221350473 } }, -- vogtei/room/[-03+04+00:I]
    { num = 139566894, name = "Auf einer Wiese", x = 8, y = -1, z = 0, exits = { ["norden"] = 230409055, ["osten"] = 179090021, ["suedwesten"] = 145893684 } }, -- waeldchen/room/[+08-01+00:O]
    { num = 179090021, name = "Ein Waldweg", x = 9, y = -1, z = 0, exits = { ["suedosten"] = 106392582, ["westen"] = 139566894 } }, -- waeldchen/room/[+09-01+00:O]
    { num = 106392582, name = "Ein Waldweg", x = 10, y = -2, z = 0, exits = { ["nordwesten"] = 179090021, ["osten"] = 150446605 } }, -- waeldchen/room/[+10-02+00:O]
    { num = 150446605, name = "Ein Waldweg", x = 11, y = -2, z = 0, exits = { ["osten"] = 168435577, ["westen"] = 106392582 } }, -- waeldchen/room/[+11-02+00:O]
    { num = 86334996, name = "Ein Waldweg", x = 11, y = -5, z = 0, exits = { ["osten"] = 81558852, ["westen"] = 173150303 } }, -- waeldchen/room/[+11-05+00:O]
    { num = 168435577, name = "Ein Waldweg", x = 12, y = -2, z = 0, exits = { ["nordosten"] = 229737757, ["suedosten"] = 37652373, ["westen"] = 150446605 } }, -- waeldchen/room/[+12-02+00:O]
    { num = 81558852, name = "Ein Waldweg", x = 12, y = -5, z = 0, exits = { ["nordosten"] = 138787003, ["westen"] = 86334996 } }, -- waeldchen/room/[+12-05+00:O]
    { num = 229737757, name = "Ein Waldweg", x = 13, y = -1, z = 0, exits = { ["nordosten"] = 244723094, ["suedwesten"] = 168435577 } }, -- waeldchen/room/[+13-01+00:O]
    { num = 37652373, name = "Ein Waldweg", x = 13, y = -3, z = 0, exits = { ["nordwesten"] = 168435577, ["osten"] = 41449539, ["sueden"] = 138787003 } }, -- waeldchen/room/[+13-03+00:O]
    { num = 138787003, name = "Ein Waldweg", x = 13, y = -4, z = 0, exits = { ["norden"] = 37652373, ["suedwesten"] = 81558852 } }, -- waeldchen/room/[+13-04+00:O]
    { num = 244723094, name = "Ein Waldweg", x = 14, y = 0, z = 0, exits = { ["osten"] = 231740716, ["suedwesten"] = 229737757 } }, -- waeldchen/room/[+14+00+00:O]
    { num = 41449539, name = "Ein Waldweg", x = 14, y = -3, z = 0, exits = { ["suedosten"] = 163709560, ["westen"] = 37652373 } }, -- waeldchen/room/[+14-03+00:O]
    { num = 231740716, name = "Ein Waldweg", x = 15, y = 0, z = 0, exits = { ["osten"] = 80837758, ["westen"] = 244723094 } }, -- waeldchen/room/[+15+00+00:O]
    { num = 163709560, name = "Ein Fischteich im Eichenwaeldchen", x = 15, y = -4, z = 0, exits = { ["nordwesten"] = 41449539 } }, -- waeldchen/room/[+15-04+00:O]
    { num = 135825284, name = "Der Krähenacker", x = 3, y = -5, z = 0, exits = { ["osten"] = 59972776 } }, -- weizenfeld/room/[+03-05+00:O]
    { num = 137150067, name = "Zertrampeltes Korn", x = 4, y = -4, z = 0, exits = { ["osten"] = 233595774, ["sueden"] = 59972776 } }, -- weizenfeld/room/[+04-04+00:O]
    { num = 59972776, name = "Am Strohhaufen", x = 4, y = -5, z = 0, exits = { ["norden"] = 137150067, ["suedosten"] = 176048892, ["westen"] = 135825284 } }, -- weizenfeld/room/[+04-05+00:O]
    { num = 224546737, name = "In der Garbenhütte", x = 4, y = -7, z = 0, exits = { ["osten"] = 82956352 } }, -- weizenfeld/room/[+04-07+00:I]
    { num = 185740569, name = "Eine Schneise im Weizen", x = 5, y = -3, z = 0, exits = { ["norden"] = 122862520, ["sueden"] = 233595774 } }, -- weizenfeld/room/[+05-03+00:O]
    { num = 233595774, name = "Bei der Vogelscheuche", x = 5, y = -4, z = 0, exits = { ["norden"] = 185740569, ["osten"] = 226071586, ["westen"] = 137150067 } }, -- weizenfeld/room/[+05-04+00:O]
    { num = 176048892, name = "Das Lager der Wichte", x = 5, y = -6, z = 0, exits = { ["nordosten"] = 182761126, ["nordwesten"] = 59972776, ["sueden"] = 82956352 } }, -- weizenfeld/room/[+05-06+00:O]
    { num = 82956352, name = "Das Diebesgut", x = 5, y = -7, z = 0, exits = { ["norden"] = 176048892, ["westen"] = 224546737 } }, -- weizenfeld/room/[+05-07+00:O]
    { num = 226071586, name = "Am umgekippten Karren", x = 6, y = -4, z = 0, exits = { ["sueden"] = 182761126, ["westen"] = 233595774 } }, -- weizenfeld/room/[+06-04+00:O]
    { num = 182761126, name = "Am Graben", x = 6, y = -5, z = 0, exits = { ["norden"] = 226071586, ["osten"] = 58113062, ["suedwesten"] = 176048892 } }, -- weizenfeld/room/[+06-05+00:O]
    { num = 58113062, name = "Bei den Mauselöchern", x = 7, y = -5, z = 0, exits = { ["westen"] = 182761126 } }, -- weizenfeld/room/[+07-05+00:O]
    { num = 222370799, name = "Die Zweigstelle der Abenteurergilde in Entenweiler", x = 3, y = -1, z = 0, exits = { ["westen"] = 211068324 } }, -- /gilden/abenteurer/gilde:entenweiler
  },
}
