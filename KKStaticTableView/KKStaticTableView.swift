//
//  KKStaticTableView.swift
//  KKStaticTableView
//
//  Migrated to Swift from Objective-C
//  Original created by Keisuke Karijuku on 2013/11/20.
//  Copyright (c) 2013年 IRIE JUNYA. All rights reserved.
//

import UIKit

// MARK: - KKStaticTableViewCellType

public enum KKStaticTableViewCellType: Int {
    case `default`
    case subTitle
    case value1
    case custom
}

// MARK: - KKStaticTableViewSectionItem

public class KKStaticTableViewSectionItem: NSObject {
    public var title: String = ""
    public var detail: String = ""
    public var cells: [KKStaticTableViewRowItem] = []
}

// MARK: - KKStaticTableViewRowItem

public class KKStaticTableViewRowItem: NSObject {
    public var type: KKStaticTableViewCellType = .default
    public var title: String = ""
    public var subTitle: String = ""
    public var customCell: ((UITableViewCell, IndexPath) -> Void)?
    public var customCellHeight: CGFloat = .leastNormalMagnitude
    public var didSelectCellAction: ((KKStaticTableView, IndexPath) -> Void)?
    public var customCellClass: AnyClass?
}

// MARK: - KKStaticTableView

open class KKStaticTableView: UITableView {

    // MARK: - Properties

    private(set) public var sections: [KKStaticTableViewSectionItem] = []

    public var cellTextColor: UIColor = .black
    public var cellTextFont: UIFont = .systemFont(ofSize: 17)
    public var cellDetailTextColor: UIColor = .gray
    public var cellDetailTextFontTypeSubTitle: UIFont = .systemFont(ofSize: 12)
    public var cellDetailTextFontTypeValue1: UIFont = .systemFont(ofSize: 17)

    // MARK: - Initialization

    public override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        commonInit()
    }

    required public init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        dataSource = self
        delegate = self
        isExclusiveTouch = true
    }

    // MARK: - Section Management

    @discardableResult
    public func addSection(withTitle sectionTitle: String) -> KKStaticTableViewSectionItem? {
        for section in sections {
            if section.title == sectionTitle {
                print("その名前のセクションが既に存在します。")
                return nil
            }
        }
        let newSection = KKStaticTableViewSectionItem()
        newSection.title = sectionTitle
        sections.append(newSection)
        return newSection
    }

    @discardableResult
    public func addSection(withTitle sectionTitle: String, description: String?) -> KKStaticTableViewSectionItem? {
        for section in sections {
            if section.title == sectionTitle {
                print("その名前のセクションが既に存在します。")
                return nil
            }
        }
        let newSection = KKStaticTableViewSectionItem()
        newSection.title = sectionTitle
        newSection.detail = description ?? ""
        sections.append(newSection)
        return newSection
    }

    // MARK: - Cell Management

    @discardableResult
    public func addCell(atSection sectionTitle: String,
                       cellTitle: String,
                       didSelect: ((KKStaticTableView, IndexPath) -> Void)?) -> KKStaticTableViewRowItem? {
        for section in sections {
            if section.title == sectionTitle {
                let newStaticCell = KKStaticTableViewRowItem()
                newStaticCell.type = .default
                newStaticCell.title = cellTitle
                newStaticCell.didSelectCellAction = didSelect
                section.cells.append(newStaticCell)
                return newStaticCell
            }
        }
        print("[Error]その名前のセクションがありません。")
        return nil
    }

    @discardableResult
    public func addCell(atSection sectionTitle: String,
                       staticCellType cellType: KKStaticTableViewCellType,
                       cell: ((UITableViewCell, IndexPath) -> Void)?,
                       cellHeight: CGFloat,
                       didSelect: ((KKStaticTableView, IndexPath) -> Void)?) -> KKStaticTableViewRowItem? {
        for section in sections {
            if section.title == sectionTitle {
                let newStaticCell = KKStaticTableViewRowItem()
                newStaticCell.type = cellType
                newStaticCell.customCell = cell
                newStaticCell.customCellHeight = cellHeight
                newStaticCell.didSelectCellAction = didSelect
                section.cells.append(newStaticCell)
                return newStaticCell
            }
        }
        print("[Error]その名前のセクションがありません。")
        return nil
    }

    @discardableResult
    public func addCell(atSection sectionTitle: String,
                       customCellClass: AnyClass,
                       cell: ((UITableViewCell, IndexPath) -> Void)?,
                       cellHeight: CGFloat,
                       didSelect: ((KKStaticTableView, IndexPath) -> Void)?) -> KKStaticTableViewRowItem? {
        for section in sections {
            if section.title == sectionTitle {
                let newStaticCell = KKStaticTableViewRowItem()
                newStaticCell.type = .custom
                newStaticCell.customCell = cell
                newStaticCell.customCellClass = customCellClass
                newStaticCell.customCellHeight = cellHeight
                newStaticCell.didSelectCellAction = didSelect
                section.cells.append(newStaticCell)
                return newStaticCell
            }
        }
        print("[Error]その名前のセクションがありません。")
        return nil
    }

    // MARK: - Reload Methods

    public func reloadSection(_ staticSection: KKStaticTableViewSectionItem) {
        if let index = sections.firstIndex(of: staticSection) {
            reloadSections(IndexSet(integer: index), with: .automatic)
        }
    }

    public func reloadSection(withTitle sectionTitle: String) {
        for section in sections {
            if section.title == sectionTitle {
                if let index = sections.firstIndex(of: section) {
                    reloadSections(IndexSet(integer: index), with: .automatic)
                }
            }
        }
    }

    public func reloadCell(_ staticCell: KKStaticTableViewRowItem) {
        for section in sections {
            if let cellIndex = section.cells.firstIndex(of: staticCell),
               let sectionIndex = sections.firstIndex(of: section) {
                let indexPath = IndexPath(row: cellIndex, section: sectionIndex)
                reloadRows(at: [indexPath], with: .automatic)
            }
        }
    }

    // MARK: - Remove Methods

    public func removeSection(_ staticSection: KKStaticTableViewSectionItem) {
        if let index = sections.firstIndex(of: staticSection) {
            sections.remove(at: index)
            reloadData()
        }
    }

    public func removeCell(_ staticCell: KKStaticTableViewRowItem) {
        for section in sections {
            if let cellIndex = section.cells.firstIndex(of: staticCell) {
                section.cells.remove(at: cellIndex)
                if let sectionIndex = sections.firstIndex(of: section) {
                    reloadSections(IndexSet(integer: sectionIndex), with: .automatic)
                }
            }
        }
    }
}

// MARK: - UITableViewDataSource

extension KKStaticTableView: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count
    }

    public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        let staticSection = sections[section]
        return staticSection.title.isEmpty ? nil : staticSection.title
    }

    public func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        let staticSection = sections[section]
        return staticSection.detail.isEmpty ? nil : staticSection.detail
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let staticSection = sections[section]
        return staticSection.cells.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let staticSection = sections[indexPath.section]
        let staticCell = staticSection.cells[indexPath.row]

        var identifier: String
        if staticCell.type != .custom {
            identifier = "\(NSStringFromClass(UITableViewCell.self))\(staticCell.type.rawValue)"
        } else {
            identifier = NSStringFromClass(staticCell.customCellClass ?? UITableViewCell.self)
        }

        var cell = dequeueReusableCell(withIdentifier: identifier)

        if cell == nil {
            switch staticCell.type {
            case .default:
                cell = UITableViewCell(style: .default, reuseIdentifier: identifier)
            case .subTitle:
                cell = UITableViewCell(style: .subtitle, reuseIdentifier: identifier)
            case .value1:
                cell = UITableViewCell(style: .value1, reuseIdentifier: identifier)
            case .custom:
                if let customClass = staticCell.customCellClass as? UITableViewCell.Type {
                    cell = customClass.init()
                } else {
                    cell = UITableViewCell(style: .default, reuseIdentifier: identifier)
                }
            }
        }

        guard let cell = cell else {
            return UITableViewCell()
        }

        // Reset cell state
        cell.imageView?.image = nil
        cell.accessoryView = nil
        cell.accessoryType = .none
        cell.selectionStyle = .default

        // Apply styles
        cell.textLabel?.textColor = cellTextColor
        cell.textLabel?.alpha = 1.0
        cell.detailTextLabel?.textColor = cellDetailTextColor
        cell.detailTextLabel?.alpha = 1.0
        cell.textLabel?.font = cellTextFont

        if staticCell.type == .subTitle {
            cell.detailTextLabel?.font = cellDetailTextFontTypeSubTitle
        } else if staticCell.type == .value1 {
            cell.detailTextLabel?.font = cellDetailTextFontTypeValue1
        }

        // Set content
        if !staticCell.title.isEmpty {
            cell.textLabel?.text = staticCell.title
        }
        if !staticCell.subTitle.isEmpty {
            cell.detailTextLabel?.text = staticCell.subTitle
        }

        // Custom cell configuration
        staticCell.customCell?(cell, indexPath)

        cell.setNeedsDisplay()
        return cell
    }
}

// MARK: - UITableViewDelegate

extension KKStaticTableView: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let staticSection = sections[indexPath.section]
        let cell = staticSection.cells[indexPath.row]

        if cell.customCellHeight != .leastNormalMagnitude {
            return cell.customCellHeight
        }

        return 44.0
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let staticSection = sections[indexPath.section]
        let cell = staticSection.cells[indexPath.row]

        cell.didSelectCellAction?(self, indexPath)

        deselectRow(at: indexPath, animated: true)
    }
}
