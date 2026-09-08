//
//  MKSMDevEUICell.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2026/9/8.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKSMDevEUICell.h"

#import "Masonry.h"

#import "MKMacroDefines.h"
#import "NSString+MKAdd.h"
#import "UIView+MKAdd.h"

@implementation MKSMDevEUICellModel
@end

@interface MKSMDevEUICell ()

@property (nonatomic, strong)UILabel *msgLabel;

@end

@implementation MKSMDevEUICell

+ (MKSMDevEUICell *)initCellWithTableView:(UITableView *)tableView {
    MKSMDevEUICell *cell = [tableView dequeueReusableCellWithIdentifier:@"MKSMDevEUICellIdenty"];
    if (!cell) {
        cell = [[MKSMDevEUICell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"MKSMDevEUICellIdenty"];
    }
    return cell;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self.contentView addSubview:self.msgLabel];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self.msgLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(15.f);
        make.right.mas_equalTo(-15.f);
        make.centerY.mas_equalTo(self.contentView.mas_centerY);
        make.height.mas_equalTo(MKFont(15.f).lineHeight);
    }];
}

#pragma mark - setter
- (void)setDataModel:(MKSMDevEUICellModel *)dataModel {
    _dataModel = nil;
    _dataModel = dataModel;
    if (!_dataModel || ![_dataModel isKindOfClass:MKSMDevEUICellModel.class]) {
        return;
    }
    self.msgLabel.text = [@"DevEUI:" stringByAppendingString:SafeStr(_dataModel.devEUI)];
}

#pragma mark - getter
- (UILabel *)msgLabel {
    if (!_msgLabel) {
        _msgLabel = [[UILabel alloc] init];
        _msgLabel.textColor = DEFAULT_TEXT_COLOR;
        _msgLabel.textAlignment = NSTextAlignmentLeft;
        _msgLabel.font = MKFont(15.f);
    }
    return _msgLabel;
}

@end
