//
//  MKSMSelftestController.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKSMSelftestController.h"

#import "Masonry.h"

#import "MKMacroDefines.h"
#import "MKBaseTableView.h"
#import "UIView+MKAdd.h"
#import "UITableView+MKAdd.h"

#import "MKHudManager.h"
#import "MKAlertController.h"
#import "MKTextSwitchCell.h"
#import "MKTableSectionLineHeader.h"

#import "MKSMTextButtonCell.h"

#import "MKSMInterface+MKSMConfig.h"

#import "MKSMSelftestModel.h"

#import "MKSMDeviceInfoCell.h"

#import "MKSMSelftestCell.h"
#import "MKSMPCBAStatusCell.h"

#import "MKSMSlaveUpdateController.h"

@interface MKSMSelftestController ()<UITableViewDelegate,
UITableViewDataSource,
MKSMTextButtonCellDelegate,
mk_textSwitchCellDelegate>

@property (nonatomic, strong)MKBaseTableView *tableView;

@property (nonatomic, strong)NSMutableArray *section0List;

@property (nonatomic, strong)NSMutableArray *section1List;

@property (nonatomic, strong)NSMutableArray *section2List;

@property (nonatomic, strong)NSMutableArray *section3List;

@property (nonatomic, strong)NSMutableArray *section4List;

@property (nonatomic, strong)NSMutableArray *section5List;

@property (nonatomic, strong)NSMutableArray *section6List;

@property (nonatomic, strong)NSMutableArray *headerList;

@property (nonatomic, strong)MKSMSelftestModel *dataModel;

@end

@implementation MKSMSelftestController

- (void)dealloc {
    NSLog(@"MKSMSelftestController销毁");
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self loadSubViews];
    [self readDataFromDevice];
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        return 60.f;
    }
    
    return 44.f;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10.f;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    MKTableSectionLineHeader *headerView = [MKTableSectionLineHeader initHeaderViewWithTableView:tableView];
    headerView.headerModel = self.headerList[section];
    return headerView;
}

#pragma mark - UITableViewDataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.headerList.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return self.section0List.count;
    }
    if (section == 1) {
        return self.section1List.count;
    }
    if (section == 2) {
        return self.section2List.count;
    }
    if (section == 3) {
        return self.section3List.count;
    }
    if (section == 4) {
        return self.section4List.count;
    }
    if (section == 5) {
        return self.section5List.count;
    }
    if (section == 6) {
        return self.section6List.count;
    }
    
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        MKSMSelftestCell *cell = [MKSMSelftestCell initCellWithTableView:tableView];
        cell.dataModel = self.section0List[indexPath.row];
        return cell;
    }
    if (indexPath.section == 1) {
        MKSMPCBAStatusCell *cell = [MKSMPCBAStatusCell initCellWithTableView:tableView];
        cell.dataModel = self.section1List[indexPath.row];
        return cell;
    }
    if (indexPath.section == 2) {
        MKSMPCBAStatusCell *cell = [MKSMPCBAStatusCell initCellWithTableView:tableView];
        cell.dataModel = self.section2List[indexPath.row];
        return cell;
    }
    if (indexPath.section == 3) {
        MKSMTextButtonCell *cell = [MKSMTextButtonCell initCellWithTableView:tableView];
        cell.dataModel = self.section3List[indexPath.row];
        cell.delegate = self;
        return cell;
    }
    if (indexPath.section == 4) {
        MKSMDeviceInfoCell *cell = [MKSMDeviceInfoCell initCellWithTableView:tableView];
        cell.dataModel = self.section4List[indexPath.row];
        return cell;
    }
    if (indexPath.section == 5) {
        MKSMDeviceInfoCell *cell = [MKSMDeviceInfoCell initCellWithTableView:tableView];
        cell.dataModel = self.section5List[indexPath.row];
        return cell;
    }
    MKTextSwitchCell *cell = [MKTextSwitchCell initCellWithTableView:tableView];
    cell.dataModel = self.section6List[indexPath.row];
    cell.delegate = self;
    return cell;
}

#pragma mark - mk_textSwitchCellDelegate
/// 开关状态发生改变了
/// @param isOn 当前开关状态
/// @param index 当前cell所在的index
- (void)mk_textSwitchCellStatusChanged:(BOOL)isOn index:(NSInteger)index {
    if (index == 0) {
        //Parking System Logs
        [[MKHudManager share] showHUDWithTitle:@"Config..." inView:self.view isPenetration:NO];
        [MKSMInterface sm_configParkingSystemLogs:isOn sucBlock:^{
            [[MKHudManager share] hide];
            MKTextSwitchCellModel *cellModel = self.section6List[0];
            cellModel.isOn = isOn;
            self.dataModel.logIsOn = isOn;
        } failedBlock:^(NSError * _Nonnull error) {
            [[MKHudManager share] hide];
            [self.view showCentralToast:error.userInfo[@"errorInfo"]];
            [self.tableView mk_reloadRow:0 inSection:6 withRowAnimation:UITableViewRowAnimationNone];
        }];
        return;
    }
}

#pragma mark - MKSMTextButtonCellDelegate
/// 用户点击了右侧按钮
/// @param index cell所在序列号
- (void)sm_textButtonCell_buttonAction:(NSInteger)index {
    if (index == 0) {
        //Parking FW Version
        MKSMSlaveUpdateController *vc = [[MKSMSlaveUpdateController alloc] init];
        [self.navigationController pushViewController:vc animated:YES];
        return;
    }
}

#pragma mark - interface
- (void)readDataFromDevice {
    [[MKHudManager share] showHUDWithTitle:@"Reading..." inView:self.view isPenetration:NO];
    @weakify(self);
    [self.dataModel readDataWithSucBlock:^{
        @strongify(self);
        [[MKHudManager share] hide];
        [self loadSectionDatas];
    } failedBlock:^(NSError * _Nonnull error) {
        @strongify(self);
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

#pragma mark - loadSections
- (void)loadSectionDatas {
    [self loadSection0Datas];
    [self loadSection1Datas];
    [self loadSection2Datas];
    [self loadSection3Datas];
    [self loadSection4Datas];
    [self loadSection5Datas];
    [self loadSection6Datas];
    
    for (NSInteger i = 0; i < 7; i ++) {
        MKTableSectionLineHeaderModel *headerModel = [[MKTableSectionLineHeaderModel alloc] init];
        [self.headerList addObject:headerModel];
    }
    
    [self.tableView reloadData];
}

- (void)loadSection0Datas {
    MKSMSelftestCellModel *cellModel = [[MKSMSelftestCellModel alloc] init];
    if ([self.dataModel.htStatus integerValue] == 0 && [self.dataModel.slave integerValue] == 0) {
        cellModel.value0 = @"0";
    }
    cellModel.value1 = ([self.dataModel.htStatus integerValue] == 1 ? @"1" : @"");
    cellModel.value2 = ([self.dataModel.slave integerValue] == 1 ? @"2" : @"");
    
    [self.section0List addObject:cellModel];
}

- (void)loadSection1Datas {
    MKSMPCBAStatusCellModel *cellModel = [[MKSMPCBAStatusCellModel alloc] init];
    cellModel.msg = @"PCBA Status:";
    cellModel.value0 = (([self.dataModel.pcbaStatus integerValue] == 0) ? @"0" : @"");
    cellModel.value1 = (([self.dataModel.pcbaStatus integerValue] == 1) ? @"1" : @"");
    cellModel.value2 = (([self.dataModel.pcbaStatus integerValue] == 2) ? @"2" : @"");
    [self.section1List addObject:cellModel];
}

- (void)loadSection2Datas {
    MKSMPCBAStatusCellModel *cellModel = [[MKSMPCBAStatusCellModel alloc] init];
    cellModel.msg = @"Calibration Status:";
    cellModel.value0 = (self.dataModel.calibrationStatus ? @"" : @"0");
    cellModel.value1 = (self.dataModel.calibrationStatus ? @"1" : @"");
    cellModel.value2 = @"";
    [self.section2List addObject:cellModel];
}

- (void)loadSection3Datas {
    MKSMTextButtonCellModel *cellModel = [[MKSMTextButtonCellModel alloc] init];
    cellModel.index = 0;
    cellModel.leftMsg = @"Parking FW Version";
    cellModel.rightMsg = self.dataModel.fwVersion;
    cellModel.rightButtonTitle = @"DFU";
    [self.section3List addObject:cellModel];
}

- (void)loadSection4Datas {
    MKSMDeviceInfoCellModel *cellModel = [[MKSMDeviceInfoCellModel alloc] init];
    cellModel.leftMsg = @"Parking HW Version";
    cellModel.rightMsg = self.dataModel.hwVersion;
    [self.section4List addObject:cellModel];
}

- (void)loadSection5Datas {
    MKSMDeviceInfoCellModel *cellModel = [[MKSMDeviceInfoCellModel alloc] init];
    cellModel.leftMsg = @"Parking Protocol Version";
    cellModel.rightMsg = self.dataModel.proticolVersion;
    [self.section5List addObject:cellModel];
}

- (void)loadSection6Datas {
    MKTextSwitchCellModel *cellModel = [[MKTextSwitchCellModel alloc] init];
    cellModel.index = 0;
    cellModel.msg = @"Parking System Logs";
    cellModel.isOn = self.dataModel.logIsOn;
    [self.section6List addObject:cellModel];
}

#pragma mark - UI
- (void)loadSubViews {
    self.defaultTitle = @"Selftest Interface";
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(0);
        make.right.mas_equalTo(0);
        make.top.mas_equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.bottom.mas_equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
}

#pragma mark - getter
- (MKBaseTableView *)tableView {
    if (!_tableView) {
        _tableView = [[MKBaseTableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.delegate = self;
        _tableView.dataSource = self;
    }
    return _tableView;
}

- (NSMutableArray *)section0List {
    if (!_section0List) {
        _section0List = [NSMutableArray array];
    }
    return _section0List;
}

- (NSMutableArray *)section1List {
    if (!_section1List) {
        _section1List = [NSMutableArray array];
    }
    return _section1List;
}

- (NSMutableArray *)section2List {
    if (!_section2List) {
        _section2List = [NSMutableArray array];
    }
    return _section2List;
}

- (NSMutableArray *)section3List {
    if (!_section3List) {
        _section3List = [NSMutableArray array];
    }
    return _section3List;
}

- (NSMutableArray *)section4List {
    if (!_section4List) {
        _section4List = [NSMutableArray array];
    }
    return _section4List;
}

- (NSMutableArray *)section5List {
    if (!_section5List) {
        _section5List = [NSMutableArray array];
    }
    return _section5List;
}

- (NSMutableArray *)section6List {
    if (!_section6List) {
        _section6List = [NSMutableArray array];
    }
    return _section6List;
}

- (NSMutableArray *)headerList {
    if (!_headerList) {
        _headerList = [NSMutableArray array];
    }
    return _headerList;
}

- (MKSMSelftestModel *)dataModel {
    if (!_dataModel) {
        _dataModel = [[MKSMSelftestModel alloc] init];
    }
    return _dataModel;
}

@end
