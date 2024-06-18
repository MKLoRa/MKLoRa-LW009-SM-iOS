//
//  MKSMFilterBeaconCell.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <MKBaseModuleLibrary/MKBaseCell.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMFilterBeaconCellModel : NSObject

@property (nonatomic, assign)NSInteger index;

@property (nonatomic, copy)NSString *msg;

@property (nonatomic, copy)NSString *minValue;

@property (nonatomic, copy)NSString *maxValue;

@end

@protocol MKSMFilterBeaconCellDelegate <NSObject>

- (void)mk_sm_beaconMinValueChanged:(NSString *)value index:(NSInteger)index;

- (void)mk_sm_beaconMaxValueChanged:(NSString *)value index:(NSInteger)index;

@end

@interface MKSMFilterBeaconCell : MKBaseCell

@property (nonatomic, strong)MKSMFilterBeaconCellModel *dataModel;

@property (nonatomic, weak)id <MKSMFilterBeaconCellDelegate>delegate;

+ (MKSMFilterBeaconCell *)initCellWithTableView:(UITableView *)tableView;

@end

NS_ASSUME_NONNULL_END
