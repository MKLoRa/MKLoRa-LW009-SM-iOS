//
//  MKSMDeviceInfoCell.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <MKBaseModuleLibrary/MKBaseCell.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMDeviceInfoCellModel : NSObject

@property (nonatomic, copy)NSString *leftMsg;

@property (nonatomic, copy)NSString *rightMsg;

- (CGFloat)cellHeightWithContentWidth:(CGFloat)width;

@end

@interface MKSMDeviceInfoCell : MKBaseCell

@property (nonatomic, strong)MKSMDeviceInfoCellModel *dataModel;

+ (MKSMDeviceInfoCell *)initCellWithTableView:(UITableView *)tableView;

@end

NS_ASSUME_NONNULL_END
