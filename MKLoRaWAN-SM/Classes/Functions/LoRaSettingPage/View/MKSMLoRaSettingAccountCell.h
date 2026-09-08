//
//  MKSMLoRaSettingAccountCell.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2026/9/8.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import <MKBaseModuleLibrary/MKBaseCell.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMLoRaSettingAccountCellModel : NSObject

@property (nonatomic, copy)NSString *account;

@end

@protocol MKSMLoRaSettingAccountCellDelegate <NSObject>

- (void)sm_loRaSettingAccountCell_logoutBtnPressed;

@end

@interface MKSMLoRaSettingAccountCell : MKBaseCell

@property (nonatomic, strong)MKSMLoRaSettingAccountCellModel *dataModel;

@property (nonatomic, weak)id <MKSMLoRaSettingAccountCellDelegate>delegate;

+ (MKSMLoRaSettingAccountCell *)initCellWithTableView:(UITableView *)tableView;

@end

NS_ASSUME_NONNULL_END
