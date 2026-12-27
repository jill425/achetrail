extension Copy {
    static func name(_ medicine: MedicineClass) -> String {
        switch medicine {
        case .simpleAnalgesic: "一般止痛藥（單方乙醯胺酚、布洛芬等）"
        case .triptan: "翠普登類"
        case .ergot: "麥角類"
        case .opioid: "鴉片類"
        case .combination: "複方止痛藥（含咖啡因或可待因等）"
        }
    }

    static func notice(for level: MedicineOveruseLevel) -> String? {
        switch level {
        case .belowThreshold: nil
        case .nearThreshold: "本月吃止痛藥的天數接近常見的參考上限，可以留意。"
        case .reachedThreshold: "本月吃止痛藥的天數已達到常見的參考上限。下次回診時，可以帶這份紀錄和醫師討論。"
        }
    }
}
