//
//  MKSMScanPageCell.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <MKBaseModuleLibrary/MKBaseCell.h>

NS_ASSUME_NONNULL_BEGIN

@protocol MKSMScanPageCellDelegate <NSObject>

/// 连接按钮点击事件
/// @param index 当前cell的row
- (void)sm_scanCellConnectButtonPressed:(NSInteger)index;

@end

@class MKSMScanPageModel;
@interface MKSMScanPageCell : MKBaseCell

@property (nonatomic, strong)MKSMScanPageModel *dataModel;

@property (nonatomic, weak)id <MKSMScanPageCellDelegate>delegate;

+ (MKSMScanPageCell *)initCellWithTableView:(UITableView *)tableView;

@end

NS_ASSUME_NONNULL_END
