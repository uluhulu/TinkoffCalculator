//
//  HistoryTableViewCell.swift
//  TinkoffCalculator
//
//  Created by user on 24.05.2026.
//

import Foundation
import UIKit

class HistoryTableViewCell : UITableViewCell {
    @IBOutlet private weak var expressionLabel: UILabel!
    @IBOutlet private weak var resultLabel: UILabel!
    
    func configure(with expression: String, result: String) {
        expressionLabel.text = expression
        resultLabel.text = result
    }
    
    
}
