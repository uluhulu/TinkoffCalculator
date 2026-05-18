//
//  ViewController.swift
//  TinkoffCalculator
//
//  Created by user on 18.05.2026.
//

import UIKit
enum CalculationError : Error {
    case dividedByZero
}

enum Operation : String {
    case add = "+"
    case substract = "-"
    case multiply = "x"
    case divide = "/"
    
    func calculate(_ number1: Double, _ number2 : Double) throws -> Double {
        switch self {
        case .add:
            return number1 + number2
        case .substract:
            return number1 - number2
        case .multiply:
            return number1 * number2
        case .divide:
            if number2 == 0 {
                throw CalculationError.dividedByZero
            }
            return number1 / number2
        }
    }
}

enum CalculationHistoryItem {
    case number(Double)
    case operation(Operation)
}

class ViewController: UIViewController {
    
    
    @IBOutlet weak var label: UILabel!
    
    var calculationHistory: [CalculationHistoryItem] = []
    var calculations: [Calculation] = []
    
    let calculationHistoryStorage = CalculationHistoryStorage()
    
    private let alertView =  AlertView()
    
    @IBAction func calculatePiButtonPressed() {
            guard
                let labelText = label.text,
                let digits = numberFormatter.number(from: labelText)?.intValue,
                digits >= 0
            else {
                label.text = "Ошибка"
                return
            }
     
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self else { return }
     
                let pi = self.computePi(decimalDigits: digits)
     
                DispatchQueue.main.async {
                    self.label.text = pi
                }
            }
        }
    
    private func computePi(decimalDigits: Int) -> String {
            let iterations = max(decimalDigits + 10, 20)
     
            let scale = decimalDigits + 10
            let handler = NSDecimalNumberHandler(
                roundingMode: .plain,
                scale: Int16(scale),
                raiseOnExactness: false,
                raiseOnOverflow: false,
                raiseOnUnderflow: false,
                raiseOnDivideByZero: false
            )
     
            func arctan(reciprocal x: Int) -> NSDecimalNumber {
                let xD = NSDecimalNumber(value: x)
                let x2 = xD.multiplying(by: xD, withBehavior: handler)   // x²
                var term = NSDecimalNumber(value: 1).dividing(by: xD, withBehavior: handler)  // 1/x
                var sum  = term
     
                for n in 1...iterations {
                    term = term.dividing(by: x2, withBehavior: handler)   // делим на x²
                    let divisor = NSDecimalNumber(value: 2 * n + 1)
                    let addend  = term.dividing(by: divisor, withBehavior: handler)
                    if n % 2 == 1 {
                        sum = sum.subtracting(addend, withBehavior: handler)
                    } else {
                        sum = sum.adding(addend, withBehavior: handler)
                    }
                }
                return sum
            }
     
            let four        = NSDecimalNumber(value: 4)
            let arctan5     = arctan(reciprocal: 5)
            let arctan239   = arctan(reciprocal: 239)
            let pi = four.multiplying(
                by: four.multiplying(by: arctan5, withBehavior: handler)
                         .subtracting(arctan239, withBehavior: handler),
                withBehavior: handler
            )
     
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.minimumFractionDigits = decimalDigits
            formatter.maximumFractionDigits = decimalDigits
            formatter.usesGroupingSeparator = false
            formatter.locale = Locale(identifier: "ru_RU")
     
            return formatter.string(from: pi) ?? pi.description
        }
    
    @IBAction func buttonPressed(_ sender: UIButton) {
        guard let buttonTitle = sender.titleLabel?.text else {
            return
        }
        
        
        if buttonTitle == "," && label.text?.contains(",") == true {
            return
        }
        
        if label.text == "0" && buttonTitle != ","{
            label.text = buttonTitle
        } else {
            label.text?.append(buttonTitle)
        }
        
        if label.text == "3,141592" {
            animateAlert()
//            alertView.isHidden = false
        }
    }
    

    
    @IBAction func operationButtonPressed(_ sender: UIButton) {
        guard
            let buttonTitle = sender.titleLabel?.text,
            let buttonOperation = Operation(rawValue: buttonTitle)
        else {
            return
        }
        guard
            let labelText = label.text,
            let numberValue = numberFormatter.number(from: labelText)?.doubleValue else {
            return
        }
        calculationHistory.append(.number(numberValue))
        calculationHistory.append(.operation(buttonOperation))
        
        resetTextLabel()
            
    }
    
    @IBAction func clearButtonPressed() {
        calculationHistory.removeAll()
        
        resetTextLabel( )
    }
    
    @IBAction func calculateButtonPressed() {
        guard
            let labelText = label.text,
            let numberValue = numberFormatter.number(from: labelText)?.doubleValue else {
            return
        }
        
        
        
        calculationHistory.append(.number(numberValue))
        
        let historySnapshot = calculationHistory// <-- добавь

        
        do {
            let result = try calculate()
            
            label.text = numberFormatter.string(from: NSNumber(value: result))
            let newCalculation = Calculation(expression: historySnapshot, result: result)
            calculations.append(newCalculation)
            calculationHistoryStorage.setHistory(calculation: calculations)

        } catch {
            label.text = "Ошибка"
            label.shake()
        }
        
        
        calculationHistory.removeAll()
//        animateBackground()
        
    }
    
    
    
    
    
    lazy var numberFormatter : NumberFormatter = {
        let numberFormatter = NumberFormatter()
        
        numberFormatter.usesGroupingSeparator = true
        numberFormatter.locale = Locale(identifier: "ru_RU")
        numberFormatter.numberStyle = .decimal
        
        return numberFormatter
    }()
    override func viewDidLoad() {
        super.viewDidLoad()
        resetTextLabel()
        
        calculations = calculationHistoryStorage.loadHistory() ?? []
        view.addSubview(alertView)
        
        alertView.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                alertView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                alertView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
                
                alertView.heightAnchor.constraint(equalToConstant: 100),
                alertView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
                alertView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
            ])
        
     
        alertView.alpha = 0
        alertView.alertText = "вы нашли пасхалку"
        
        view.subviews.forEach{
            if type(of: $0) == UIButton.self {
                $0.layer.cornerRadius = 20
            }
        }

        
        
    }
    
    func calculate() throws -> Double {
        guard case .number(let firstNumber) = calculationHistory.removeFirst() else {
            return 0
        }
        
        var currentResult = firstNumber
        
        for index in stride (from: 0, to: calculationHistory.count, by: 2) {
            guard
                case .operation(let operation) = calculationHistory[index],
                case .number(let nextNumber) = calculationHistory[index + 1]
                else { break }
            
            currentResult = try operation.calculate(currentResult, nextNumber)
        }
        return currentResult
    }
    
    @IBAction func showCalculationsList(_ sender: Any) {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        let calculationsListViewController = sb.instantiateViewController(identifier: "CalculationsListViewController")
        
        if let vc = calculationsListViewController as? CalculationsListViewController {
            vc.calculations = calculations
        }
        
        navigationController?.pushViewController(calculationsListViewController, animated: true)
        
        
    }
    
    func resetTextLabel() {
        label.text = "0"
    }
    func animateAlert() {
        UIView.animate(withDuration: 2) {
            self.alertView.alpha = 1
            print("\(Date()): \(self.alertView.alpha)")
        }
        
        UIView.animateKeyframes(withDuration: 0.2, delay: 0.5,) {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5,){
                self.alertView.alpha = 1
            }
            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5,){
                var newCenter = self.label.center
                newCenter.y -= self.alertView.bounds.height
                self.alertView.center = newCenter
            }
        }
    }

    func animateBackground(){
        let animation = CABasicAnimation(keyPath: "backgroundColor")
        animation.duration = 1
        animation.fromValue = UIColor.white.cgColor
        animation.toValue = UIColor.blue.cgColor
        
        view.layer.add(animation, forKey: "backgroundColor")

    }

}

extension UILabel {
    
    func shake() {
        let animation = CABasicAnimation(keyPath: "position")
        animation.duration = 0.05
        animation.repeatCount = 5
        animation.autoreverses = true
        animation.fromValue = NSValue(cgPoint: CGPoint(x: center.x-5, y: center.y))
        animation.toValue = NSValue(cgPoint : CGPoint(x: center.x+5, y: center.y))
        layer.add(animation, forKey: "position")
        
    }
}
