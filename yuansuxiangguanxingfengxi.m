% 元素相关性分析系统 - 完整功能版本（增强版）

global data element_names period_data mineral_data window_params analysis_params analysis_results data_info_text status_text results_text normalization_params normalization_method;

function yuansuxiangguanxingfengxi()

clear; clc; close all;

fprintf('=== 元素相关性分析系统 - 完整功能增强版 ===\n');

% 全局变量初始化 - 确保在函数内再次声明全局变量
global data element_names period_data mineral_data window_params analysis_params analysis_results data_info_text status_text results_text normalization_params normalization_method;
data = [];
element_names = {};
period_data = [];
mineral_data = {};
window_params = struct('window_size', 10, 'step_size', 5, 'n_windows', 0);
analysis_params = struct('correlation_threshold', 0.8, 'min_stability', 0.7);
analysis_results = struct('correlation_matrices', {}, 'high_correlations', {}, 'stability_scores', {});
data_info_text = '';
status_text = [];
results_text = [];
normalization_params = [];
normalization_method = 'none';

% 创建主界面
fig = create_main_gui();

    function fig = create_main_gui()
        % 创建主GUI界面
        fig = figure('Name', '元素相关性分析系统 v5.0', ...
                    'NumberTitle', 'off', ...
                    'MenuBar', 'none', ...
                    'ToolBar', 'none', ...
                    'Position', [100, 100, 900, 750], ...
                    'Resize', 'on', ...
                    'Color', [0.95, 0.95, 0.95]);
        
        % 标题
        uicontrol('Style', 'text', ...
                 'String', '元素相关性分析系统 v5.0', ...
                 'Position', [200, 700, 500, 40], ...
                 'FontSize', 18, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.1, 0.4, 0.8], ...
                 'ForegroundColor', 'white');
        
        % 数据管理区域
        create_section_panel('1. 数据管理', [50, 600, 350, 80]);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '📁 导入数据', ...
                 'Position', [70, 570, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.3, 0.7, 0.9], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @import_data);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '👁️ 查看数据', ...
                 'Position', [200, 570, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.2, 0.6, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @view_data);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔧 生成示例', ...
                 'Position', [330, 570, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.4, 0.6, 0.3], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @generate_sample);
        
        % 归一化设置区域
        create_section_panel('2. 归一化设置', [50, 480, 350, 80]);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔧 归一化参数', ...
                 'Position', [70, 450, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.2, 0.7, 0.6], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @set_normalization_params);
        
        % 分析设置区域
        create_section_panel('3. 分析设置', [50, 400, 350, 80]);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '⏰ 窗口参数', ...
                 'Position', [70, 370, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.9, 0.6, 0.2], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @set_window_params);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '📊 分析参数', ...
                 'Position', [200, 370, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.8, 0.5, 0.1], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @set_analysis_params);
        
        % 分析执行区域
        create_section_panel('4. 分析执行', [50, 320, 350, 80]);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🚀 开始分析', ...
                 'Position', [70, 290, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.8, 0.2, 0.2], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @start_analysis);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '📈 监控进度', ...
                 'Position', [200, 290, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.7, 0.1, 0.1], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @monitor_progress);
        
        % 结果显示区域 - 新增单个元素分析按钮
        create_section_panel('5. 结果显示', [50, 220, 350, 110]);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔍 高相关性对', ...
                 'Position', [70, 190, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.5, 0.3, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @view_high_correlations);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔬 元素对分析', ...
                 'Position', [200, 190, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.4, 0.2, 0.7], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @element_pair_analysis);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🎯 单个元素相关分析', ...
                 'Position', [70, 140, 160, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.6, 0.2, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @single_element_correlation_analysis);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '📋 分析报告', ...
                 'Position', [240, 140, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.3, 0.1, 0.6], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @view_report);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔬 进一步分析', ...
                 'Position', [70, 90, 160, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.2, 0.7, 0.5], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @advanced_analysis);
        
        % 数据导出区域
        create_section_panel('5. 数据导出', [50, 80, 350, 80]);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '💾 导出结果', ...
                 'Position', [70, 50, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.2, 0.5, 0.3], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @export_results);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🖼️ 导出图表', ...
                 'Position', [200, 50, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.1, 0.4, 0.2], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @export_plots);
        
        % 状态显示区域
        create_section_panel('系统状态', [450, 600, 400, 130]);
        
        % 全局变量已在最外层作用域声明
        global status_text;
        status_text = uicontrol('Style', 'text', ...
                               'String', '就绪 - 请点击"导入数据"开始分析', ...
                               'Position', [470, 620, 360, 90], ...
                               'FontSize', 10, ...
                               'HorizontalAlignment', 'left', ...
                               'BackgroundColor', [1, 1, 0.95], ...
                               'ForegroundColor', [0.2, 0.2, 0.2]);
        
        % 数据信息区域
        create_section_panel('数据信息', [450, 450, 400, 120]);
        
        % 全局变量已在最外层作用域声明
        global data_info_text;
        data_info_text = uicontrol('Style', 'text', ...
                                  'String', '数据信息: 未加载', ...
                                  'Position', [470, 470, 360, 70], ...
                                  'FontSize', 10, ...
                                  'HorizontalAlignment', 'left', ...
                                  'BackgroundColor', [0.98, 0.98, 0.98]);
        
        % 分析结果区域 - 优化显示信息
        create_section_panel('分析结果', [450, 300, 400, 120]);
        
        % 全局变量已在最外层作用域声明
        global results_text;
        results_text = uicontrol('Style', 'text', ...
                                'String', '分析结果: 等待分析', ...
                                'Position', [470, 320, 360, 70], ...
                                'FontSize', 10, ...
                                'HorizontalAlignment', 'left', ...
                                'BackgroundColor', [0.98, 0.98, 0.98]);
        
        % 快速操作区域
        create_section_panel('快速操作', [450, 150, 400, 120]);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔄 一键分析', ...
                 'Position', [470, 170, 120, 30], ...
                 'FontSize', 10, ...
                 'BackgroundColor', [0.8, 0.4, 0.1], ...
                 'Callback', @quick_analysis);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '❓ 使用帮助', ...
                 'Position', [600, 170, 120, 30], ...
                 'FontSize', 10, ...
                 'BackgroundColor', [0.1, 0.5, 0.7], ...
                 'Callback', @show_help);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🧹 清除数据', ...
                 'Position', [730, 170, 100, 30], ...
                 'FontSize', 10, ...
                 'BackgroundColor', [0.7, 0.2, 0.2], ...
                 'Callback', @clear_data);
        
        % 初始化其他全局变量（已在最外层作用域声明）
        global analysis_results window_params analysis_params;
        % 重新初始化这些变量，确保它们在函数内部被正确赋值
        analysis_results = struct();
        window_params = struct('window_size', 20, 'step_size', 5, 'n_windows', 0);
        analysis_params = struct('correlation_threshold', 0.6, 'significance_level', 0.05);
        
        % 创建分区面板函数
        function create_section_panel(title, position)
            uipanel('Title', title, ...
                   'FontSize', 12, ...
                   'FontWeight', 'bold', ...
                   'BackgroundColor', [0.9, 0.95, 1.0], ...
                   'Position', position);
        end
    end



    function update_status(message)
        % 更新状态显示
        % 全局变量已在最外层作用域声明
        global status_text;
        current_time = datestr(now, 'HH:MM:SS');
        new_text = sprintf('[%s] %s\n\n操作日志:\n• %s', current_time, message, message);
        
        % 保持最近5条日志
        current_text = get(status_text, 'String');
        if iscell(current_text)
            lines = current_text;
        else
            lines = strsplit(current_text, '\n');
        end
        
        % 添加新日志并保持最多5条
        new_lines = {new_text};
        if length(lines) > 1
            for i = 1:min(4, length(lines)-1)
                new_lines{end+1} = lines{i};
            end
        end
        
        set(status_text, 'String', new_lines);
        drawnow;
        fprintf('%s - %s\n', current_time, message);
    end

    function update_data_info()
        % 更新数据信息显示，包含期次和矿物类型
        % 全局变量已在最外层作用域声明
        global data element_names period_data mineral_data data_info_text normalization_method;
        
        if isempty(data)
            info_str = {'数据信息: 未加载'; '请点击"导入数据"或"生成示例"'; '开始分析'};
        else
            [n_samples, n_elements] = size(data);
            
            % 构建基础信息
            info_str = {sprintf('数据信息: %d个样品, %d种元素', n_samples, n_elements);
                       sprintf('数据范围: [%.2f, %.2f]', min(data(:)), max(data(:)))};
            
            % 添加归一化信息
            if ~isempty(normalization_method)
                switch normalization_method
                    case 'none'
                        norm_str = '归一化: 未使用';
                    case 'zscore'
                        norm_str = '归一化: Z-score标准化';
                    case 'minmax'
                        norm_str = '归一化: 最小-最大标准化';
                    case 'robust'
                        norm_str = '归一化: 稳健标准化';
                    otherwise
                        norm_str = sprintf('归一化: %s', normalization_method);
                end
                info_str{end+1} = norm_str;
            end
            
            % 添加期次信息
            if ~isempty(period_data)
                unique_periods = unique(period_data);
                period_str = sprintf('期次: %s', strjoin(cellfun(@num2str, num2cell(unique_periods), 'UniformOutput', false), ', '));
                info_str{end+1} = period_str;
            end
            
            % 添加矿物类型信息
            if ~isempty(mineral_data)
                unique_minerals = unique(mineral_data);
                mineral_str = sprintf('矿物类型: %s', strjoin(unique_minerals(1:min(4,length(unique_minerals))), ', '));
                if length(unique_minerals) > 4
                    mineral_str = [mineral_str, ', ...'];
                end
                info_str{end+1} = mineral_str;
            end
            
            % 添加元素信息
            info_str{end+1} = sprintf('前5元素: %s', strjoin(element_names(1:min(5,length(element_names))), ', '));
            info_str{end+1} = sprintf('数据质量: 完整 (无缺失值)');
        end
        set(data_info_text, 'String', info_str);
    end

    function update_results_info()
        % 优化结果信息显示
        % 全局变量已在最外层作用域声明
        global analysis_results results_text analysis_params;
        
        if isempty(analysis_results) || ~isfield(analysis_results, 'high_corr_pairs')
            results_str = {'分析结果: 等待分析'; '请先执行"开始分析"'; '查看详细结果'};
        else
            total_pairs = 0;
            strongest_corr = 0;
            stable_pairs = 0;
            n_windows = length(analysis_results.high_corr_pairs);
            
            for i = 1:n_windows
                if ~isempty(analysis_results.high_corr_pairs{i}) && isfield(analysis_results.high_corr_pairs{i}, 'values')
                    total_pairs = total_pairs + numel(analysis_results.high_corr_pairs{i}.values);
                    if ~isempty(analysis_results.high_corr_pairs{i}.values)
                        current_max = max(abs(analysis_results.high_corr_pairs{i}.values));
                        if current_max > strongest_corr
                            strongest_corr = current_max;
                        end
                    end
                end
            end
            
            % 统计稳定高相关对（在超过50%窗口中出现）
            if total_pairs > 0
                pair_occurrence = containers.Map('KeyType', 'char', 'ValueType', 'double');
                for win = 1:n_windows
                    if ~isempty(analysis_results.high_corr_pairs{win}) && isfield(analysis_results.high_corr_pairs{win}, 'pairs')
                        for pair = analysis_results.high_corr_pairs{win}.pairs
                            if isKey(pair_occurrence, pair{1})
                                pair_occurrence(pair{1}) = pair_occurrence(pair{1}) + 1;
                            else
                                pair_occurrence(pair{1}) = 1;
                            end
                        end
                    end
                end
                
                % 计算稳定对数量（出现次数≥50%窗口数）
                stable_threshold = ceil(n_windows * 0.5);
                stable_pairs = 0;
                pair_values = values(pair_occurrence);
                for i = 1:length(pair_values)
                    count = pair_values{i};
                    if count >= stable_threshold
                        stable_pairs = stable_pairs + 1;
                    end
                end
            end
            
            % 相关性强度分级统计
            [strong_corr, medium_corr, weak_corr] = count_correlation_strengths();
            
            results_str = {sprintf('分析完成: %d个窗口, 阈值=%.2f', n_windows, analysis_params.correlation_threshold);
                          sprintf('高相关性对: %d个 (稳定对: %d个)', total_pairs, stable_pairs);
                          sprintf('强度分布: 强(%d) 中等(%d) 弱(%d)', strong_corr, medium_corr, weak_corr);
                          sprintf('最强相关性: %.3f', strongest_corr)};
        end
        set(results_text, 'String', results_str);
    end

    function [strong, medium, weak] = count_correlation_strengths()
        % 统计不同强度的相关性对数量
        % 全局变量已在最外层作用域声明
        global analysis_results;
        
        strong = 0;  % |r| ≥ 0.8
        medium = 0;  % 0.6 ≤ |r| < 0.8
        weak = 0;    % 0.4 ≤ |r| < 0.6
        
        if isempty(analysis_results) || ~isfield(analysis_results, 'high_corr_pairs') || ~iscell(analysis_results.high_corr_pairs)
            return;
        end
        
        n_windows = length(analysis_results.high_corr_pairs);
        for win = 1:n_windows
            if ~isempty(analysis_results.high_corr_pairs{win}) && isfield(analysis_results.high_corr_pairs{win}, 'values')
                corr_values = analysis_results.high_corr_pairs{win}.values;
                if isvector(corr_values) && ~isempty(corr_values)
                    corr_values = abs(corr_values);
                    strong = strong + sum(corr_values >= 0.8);
                    medium = medium + sum(corr_values >= 0.6 & corr_values < 0.8);
                    weak = weak + sum(corr_values >= 0.4 & corr_values < 0.6);
                end
            end
        end
    end

    % 数据管理回调函数
    function import_data(~, ~)
        % 全局变量已在外部函数声明
        global data element_names period_data mineral_data normalization_params normalization_method;
        
        try
            [filename, pathname] = uigetfile({'*.csv;*.xlsx;*.mat;*.txt', '数据文件 (*.csv, *.xlsx, *.mat, *.txt)'});
            if isequal(filename, 0)
                update_status('用户取消文件选择');
                return;
            end
            
            fullpath = fullfile(pathname, filename);
            update_status(sprintf('正在导入文件: %s', filename));
            
            [data, element_names, period_data, mineral_data] = load_data_file(fullpath);
            data = validate_and_clean_data(data);
            
            % 确保期次和矿物数据与元素数据长度一致
            if length(period_data) ~= size(data, 1)
                period_data = 1:size(data, 1);
            end
            if length(mineral_data) ~= size(data, 1)
                mineral_data = repmat({'Unknown'}, size(data, 1), 1);
            end
            
            % 应用归一化
            if ~strcmp(normalization_method, 'none')
                update_status(sprintf('应用归一化: %s', normalization_method));
                [data, normalization_params] = normalize_data_by_element_with_params(data, normalization_method);
                update_status('归一化完成');
            else
                normalization_params = [];
            end
            
            update_status(sprintf('数据导入成功: %d个样品, %d种元素', size(data,1), size(data,2)));
            update_data_info();
            
        catch ME
            update_status(sprintf('导入错误: %s', ME.message));
            msgbox(sprintf('文件导入失败:\n%s', ME.message), '导入错误', 'error');
        end
    end

    function view_data(~, ~)
        % 全局变量已在外部函数声明
        global data;
        
        if isempty(data)
            update_status('错误: 请先导入数据');
            msgbox('请先导入数据或生成示例数据', '数据未加载', 'warn');
            return;
        end
        
        create_data_viewer();
    end

    function generate_sample(~, ~)
        % 全局变量已在外部函数声明
        global data element_names period_data mineral_data normalization_params normalization_method;
        
        update_status('正在生成示例数据...');
        [data, element_names, period_data, mineral_data] = generate_sample_data();
        
        % 应用归一化
        if ~strcmp(normalization_method, 'none')
            update_status(sprintf('应用归一化: %s', normalization_method));
            [data, normalization_params] = normalize_data_by_element_with_params(data, normalization_method);
            update_status('归一化完成');
        else
            normalization_params = [];
        end
        
        update_status('示例数据生成完成');
        update_data_info();
        msgbox('示例数据已生成，包含模拟的地球化学元素数据、期次和矿物类型信息', '示例数据', 'help');
    end

    % 分析设置回调函数
    function set_window_params(~, ~)
        % 全局变量已在最外层作用域声明
        global data window_params;
        
        if isempty(data)
            update_status('错误: 请先导入数据');
            msgbox('请先导入数据或生成示例数据', '数据未加载', 'warn');
            return;
        end
        
        n_samples = size(data, 1);
        
        % 创建参数设置对话框
        fig_dlg = figure('Name', '窗口参数设置', ...
                        'NumberTitle', 'off', ...
                        'MenuBar', 'none', ...
                        'ToolBar', 'none', ...
                        'Position', [400, 400, 450, 350], ...
                        'Color', [0.96, 0.96, 0.96]);
        
        uicontrol('Style', 'text', ...
                 'String', '窗口参数设置', ...
                 'Position', [50, 300, 350, 30], ...
                 'FontSize', 16, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'center');
        
        uicontrol('Style', 'text', ...
                 'String', sprintf('样品总数: %d', n_samples), ...
                 'Position', [50, 260, 350, 25], ...
                 'FontSize', 12, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'center');
        
        uicontrol('Style', 'text', ...
                 'String', '窗口大小 (样品数):', ...
                 'Position', [50, 220, 150, 25], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'left');
        
        window_size_edit = uicontrol('Style', 'edit', ...
                                   'String', num2str(window_params.window_size), ...
                                   'Position', [210, 220, 100, 25], ...
                                   'FontSize', 11, ...
                                   'BackgroundColor', 'white');
        
        uicontrol('Style', 'text', ...
                 'String', '步长 (样品数):', ...
                 'Position', [50, 180, 150, 25], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'left');
        
        step_size_edit = uicontrol('Style', 'edit', ...
                                 'String', num2str(window_params.step_size), ...
                                 'Position', [210, 180, 100, 25], ...
                                 'FontSize', 11, ...
                                 'BackgroundColor', 'white');
        
        % 计算窗口数预览
        preview_text = uicontrol('Style', 'text', ...
                               'String', sprintf('预计窗口数: %d', window_params.n_windows), ...
                               'Position', [50, 140, 350, 25], ...
                               'FontSize', 11, ...
                               'FontWeight', 'bold', ...
                               'BackgroundColor', [0.96, 0.96, 0.96], ...
                               'ForegroundColor', [0.2, 0.4, 0.8], ...
                               'HorizontalAlignment', 'center');
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔄 自动推荐', ...
                 'Position', [50, 90, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.2, 0.6, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @auto_recommend);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '✅ 确认设置', ...
                 'Position', [180, 90, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.1, 0.7, 0.3], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @confirm_settings);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '❌ 取消', ...
                 'Position', [310, 90, 100, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.8, 0.2, 0.2], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @(~,~) close(fig_dlg));
        
        function update_preview()
            try
                ws_str = get(window_size_edit, 'String');
                ss_str = get(step_size_edit, 'String');
                
                if isempty(ws_str) || isempty(ss_str)
                    set(preview_text, 'String', '预计窗口数: 输入为空');
                    return;
                end
                
                ws = str2double(ws_str);
                ss = str2double(ss_str);
                
                if isnan(ws) || isnan(ss) || ws <= 0 || ss <= 0
                    set(preview_text, 'String', '预计窗口数: 输入无效');
                    return;
                end
                
                if ws > n_samples
                    set(preview_text, 'String', '预计窗口数: 窗口大小超过样品数');
                    return;
                end
                
                n_win = max(1, floor((n_samples - ws) / ss) + 1);
                set(preview_text, 'String', sprintf('预计窗口数: %d', n_win));
            catch ME
                set(preview_text, 'String', sprintf('预计窗口数: 计算错误 - %s', ME.message));
            end
        end
        
        function auto_recommend(~, ~)
            if n_samples <= 30
                rec_window = max(8, floor(n_samples * 0.7));
                rec_step = max(2, floor(rec_window * 0.4));
            elseif n_samples <= 100
                rec_window = max(15, floor(n_samples * 0.4));
                rec_step = max(5, floor(rec_window * 0.3));
            else
                rec_window = 30;
                rec_step = 10;
            end
            
            set(window_size_edit, 'String', num2str(rec_window));
            set(step_size_edit, 'String', num2str(rec_step));
            update_preview();
        end
        
        function confirm_settings(~, ~)
            try
                ws_str = get(window_size_edit, 'String');
                ss_str = get(step_size_edit, 'String');
                
                if isempty(ws_str) || isempty(ss_str)
                    msgbox('请输入有效的数值参数', '参数错误', 'error');
                    return;
                end
                
                window_params.window_size = str2double(ws_str);
                window_params.step_size = str2double(ss_str);
                
                if isnan(window_params.window_size) || isnan(window_params.step_size) || ...
                   window_params.window_size <= 0 || window_params.step_size <= 0
                    msgbox('请输入有效的数值参数', '参数错误', 'error');
                    return;
                end
                
                % 自动调整窗口大小以适应样品数
                if window_params.window_size > n_samples
                    window_params.window_size = n_samples;
                    set(window_size_edit, 'String', num2str(window_params.window_size));
                    msgbox('窗口大小已自动调整为样品数', '参数调整', 'warn');
                end
                
                % 确保步长不超过窗口大小
                if window_params.step_size > window_params.window_size
                    window_params.step_size = window_params.window_size;
                    set(step_size_edit, 'String', num2str(window_params.step_size));
                    msgbox('步长已自动调整为窗口大小', '参数调整', 'warn');
                end
                
                window_params.n_windows = max(1, floor((n_samples - window_params.window_size) / window_params.step_size) + 1);
                
                update_status(sprintf('窗口参数设置: 大小=%d, 步长=%d, 窗口数=%d', ...
                                    window_params.window_size, window_params.step_size, window_params.n_windows));
                close(fig_dlg);
            catch ME
                msgbox(sprintf('参数错误: %s', ME.message), '参数错误', 'error');
            end
        end
        
        % 为编辑框添加实时更新
        set(window_size_edit, 'Callback', @(~,~) update_preview());
        set(step_size_edit, 'Callback', @(~,~) update_preview());
        
        % 初始预览
        update_preview();
    end

    function set_normalization_params(~, ~)
        % 全局变量已在最外层作用域声明
        global normalization_method;
        
        % 创建归一化参数设置对话框
        fig_dlg = figure('Name', '归一化参数设置', ...
                        'NumberTitle', 'off', ...
                        'MenuBar', 'none', ...
                        'ToolBar', 'none', ...
                        'Position', [400, 400, 400, 350], ...
                        'Color', [0.96, 0.96, 0.96]);
        
        uicontrol('Style', 'text', ...
                 'String', '归一化参数设置', ...
                 'Position', [50, 300, 300, 30], ...
                 'FontSize', 16, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'center');
        
        uicontrol('Style', 'text', ...
                 'String', '选择归一化方法:', ...
                 'Position', [50, 250, 200, 25], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'left');
        
        % 创建单选按钮组
        method_options = {'none', 'zscore', 'minmax', 'robust'};
        method_labels = {'无归一化', 'Z-score标准化', '最小-最大标准化', '稳健标准化'};
        button_positions = [260, 250, 100, 20];
        
        radio_buttons = zeros(4, 1);
        for i = 1:4
            radio_buttons(i) = uicontrol('Style', 'radiobutton', ...
                                         'String', method_labels{i}, ...
                                         'Position', [button_positions(1), button_positions(2) - (i-1)*30, button_positions(3), button_positions(4)], ...
                                         'BackgroundColor', [0.96, 0.96, 0.96]);
            
            % 设置默认选中
            if strcmp(normalization_method, method_options{i})
                set(radio_buttons(i), 'Value', 1);
            else
                set(radio_buttons(i), 'Value', 0);
            end
        end
        
        % 归一化方法说明
        uicontrol('Style', 'text', ...
                 'String', {'方法说明:'; ...
                           '• 无归一化: 直接使用原始数据'; ...
                           '• Z-score: (x-μ)/σ，均值为0，标准差为1'; ...
                           '• 最小-最大: (x-min)/(max-min)，范围[0,1]'; ...
                           '• 稳健: (x-median)/IQR，对异常值不敏感'}, ...
                 'Position', [50, 100, 300, 120], ...
                 'FontSize', 10, ...
                 'BackgroundColor', [0.98, 0.98, 0.9], ...
                 'HorizontalAlignment', 'left');
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '✅ 确认设置', ...
                 'Position', [50, 70, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.1, 0.7, 0.3], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @confirm_settings);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔄 恢复默认', ...
                 'Position', [180, 70, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.2, 0.6, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @reset_default);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '❌ 取消', ...
                 'Position', [310, 70, 80, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.8, 0.2, 0.2], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @(~,~) close(fig_dlg));
        
        function confirm_settings(~, ~)
            try
                % 确定选中的方法
                selected_index = find(cellfun(@(btn) get(btn, 'Value'), num2cell(radio_buttons)), 1);
                if isempty(selected_index)
                    error('请选择一种归一化方法');
                end
                
                normalization_method = method_options{selected_index};
                
                update_status(sprintf('归一化参数设置: 方法=%s', normalization_method));
                close(fig_dlg);
            catch ME
                msgbox(ME.message, '参数错误', 'error');
            end
        end
        
        function reset_default(~, ~)
            % 默认设置为无归一化
            for i = 1:4
                if i == 1
                    set(radio_buttons(i), 'Value', 1);
                else
                    set(radio_buttons(i), 'Value', 0);
                end
            end
        end
    end

    function set_analysis_params(~, ~)
        % 全局变量已在最外层作用域声明
        global analysis_params;
        
        % 创建分析参数设置对话框
        fig_dlg = figure('Name', '分析参数设置', ...
                        'NumberTitle', 'off', ...
                        'MenuBar', 'none', ...
                        'ToolBar', 'none', ...
                        'Position', [400, 400, 400, 350], ...
                        'Color', [0.96, 0.96, 0.96]);
        
        uicontrol('Style', 'text', ...
                 'String', '分析参数设置', ...
                 'Position', [50, 300, 300, 30], ...
                 'FontSize', 16, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'center');
        
        uicontrol('Style', 'text', ...
                 'String', '相关性阈值 (0.0 - 1.0):', ...
                 'Position', [50, 250, 200, 25], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'left');
        
        threshold_edit = uicontrol('Style', 'edit', ...
                                 'String', num2str(analysis_params.correlation_threshold), ...
                                 'Position', [260, 250, 100, 25], ...
                                 'FontSize', 11, ...
                                 'BackgroundColor', 'white');
        
        uicontrol('Style', 'text', ...
                 'String', '显著性水平 (0.0 - 1.0):', ...
                 'Position', [50, 210, 200, 25], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'left');
        
        siglevel_edit = uicontrol('Style', 'edit', ...
                                'String', num2str(analysis_params.significance_level), ...
                                'Position', [260, 210, 100, 25], ...
                                'FontSize', 11, ...
                                'BackgroundColor', 'white');
        
        % 相关性强度说明
        uicontrol('Style', 'text', ...
                 'String', {'参数说明:'; ...
                           '• 相关性阈值: 筛选高相关性对的标准'; ...
                           '• 显著性水平: 统计检验的显著性水平'; ...
                           '• 强度分级: 强(≥0.8), 中等(0.6-0.8), 弱(0.4-0.6)'}, ...
                 'Position', [50, 100, 300, 100], ...
                 'FontSize', 10, ...
                 'BackgroundColor', [0.98, 0.98, 0.9], ...
                 'HorizontalAlignment', 'left');
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '✅ 确认设置', ...
                 'Position', [50, 70, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.1, 0.7, 0.3], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @confirm_settings);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔄 恢复默认', ...
                 'Position', [180, 70, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.2, 0.6, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @reset_default);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '❌ 取消', ...
                 'Position', [310, 70, 80, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.8, 0.2, 0.2], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @(~,~) close(fig_dlg));
        
        function confirm_settings(~, ~)
            try
                analysis_params.correlation_threshold = str2double(get(threshold_edit, 'String'));
                analysis_params.significance_level = str2double(get(siglevel_edit, 'String'));
                
                % 参数验证
                if analysis_params.correlation_threshold < 0 || analysis_params.correlation_threshold > 1
                    error('相关性阈值必须在0-1之间');
                end
                if analysis_params.significance_level < 0 || analysis_params.significance_level > 1
                    error('显著性水平必须在0-1之间');
                end
                
                update_status(sprintf('分析参数设置: 相关性阈值=%.2f, 显著性水平=%.3f', ...
                                    analysis_params.correlation_threshold, analysis_params.significance_level));
                close(fig_dlg);
            catch ME
                msgbox(ME.message, '参数错误', 'error');
            end
        end
        
        function reset_default(~, ~)
            set(threshold_edit, 'String', '0.6');
            set(siglevel_edit, 'String', '0.05');
        end
    end

    % 分析执行回调函数
    function start_analysis(~, ~)
        % 全局变量已在外部函数声明
        global data analysis_results window_params analysis_params;
        
        if isempty(data)
            update_status('错误: 请先导入数据');
            msgbox('请先导入数据或生成示例数据', '数据未加载', 'warn');
            return;
        end
        
        if window_params.n_windows == 0
            update_status('错误: 请先设置窗口参数');
            msgbox('请先设置窗口参数', '参数未设置', 'warn');
            return;
        end
        
        update_status('开始窗口化分析...');
        
        % 执行分析
        analysis_results = perform_window_analysis_gui(data, element_names, window_params, analysis_params);
        
        update_status('窗口化分析完成');
        update_results_info();
        msgbox('分析完成！可以查看高相关性对和详细分析结果', '分析完成', 'help');
    end

    function monitor_progress(~, ~)
        % 全局变量已在最外层作用域声明
        global analysis_results;
        
        if isempty(analysis_results) || ~isfield(analysis_results, 'correlation_matrices')
            update_status('错误: 请先执行分析');
            msgbox('请先执行分析', '分析未完成', 'warn');
            return;
        end
        
        create_progress_monitor();
    end

    % 结果显示回调函数
    function view_high_correlations(~, ~)
        % 全局变量已在最外层作用域声明
        global analysis_results;
        
        if isempty(analysis_results) || ~isfield(analysis_results, 'high_corr_pairs')
            update_status('错误: 请先执行分析');
            msgbox('请先执行分析', '分析未完成', 'warn');
            return;
        end
        
        create_high_corr_viewer();
    end

    function element_pair_analysis(~, ~)
        % 全局变量已在外部函数声明
        global data analysis_results;
        
        if isempty(data)
            update_status('错误: 请先导入数据');
            msgbox('请先导入数据或生成示例数据', '数据未加载', 'warn');
            return;
        end
        
        if isempty(analysis_results) || ~isfield(analysis_results, 'correlation_matrices')
            update_status('错误: 请先执行分析');
            msgbox('请先执行分析', '分析未完成', 'warn');
            return;
        end
        
        create_element_pair_selector();
    end

    % 新增：单个元素相关分析回调函数
    function single_element_correlation_analysis(~, ~)
        % 全局变量已在外部函数声明
        global data analysis_results;
        
        if isempty(data)
            update_status('错误: 请先导入数据');
            msgbox('请先导入数据或生成示例数据', '数据未加载', 'warn');
            return;
        end
        
        if isempty(analysis_results) || ~isfield(analysis_results, 'correlation_matrices')
            update_status('错误: 请先执行分析');
            msgbox('请先执行分析', '分析未完成', 'warn');
            return;
        end
        
        create_single_element_selector();
    end

    function view_report(~, ~)
        % 全局变量已在最外层作用域声明
        global analysis_results;
        
        if isempty(analysis_results) || ~isfield(analysis_results, 'correlation_matrices')
            update_status('错误: 请先执行分析');
            msgbox('请先执行分析', '分析未完成', 'warn');
            return;
        end
        
        create_analysis_report();
    end

    % 数据导出回调函数
    function export_results(~, ~)
        % 全局变量已在最外层作用域声明
        global analysis_results element_names window_params analysis_params;
        
        if isempty(analysis_results) || ~isfield(analysis_results, 'correlation_matrices')
            update_status('错误: 请先执行分析');
            msgbox('请先执行分析', '分析未完成', 'warn');
            return;
        end
        
        [filename, pathname] = uiputfile('*.mat', '保存分析结果');
        if isequal(filename, 0)
            update_status('用户取消保存');
            return;
        end
        
        fullpath = fullfile(pathname, filename);
        
        results = struct();
        results.analysis_results = analysis_results;
        results.element_names = element_names;
        results.window_params = window_params;
        results.analysis_params = analysis_params;
        results.timestamp = datestr(now);
        results.description = '元素相关性分析结果';
        
        save(fullpath, 'results');
        update_status(sprintf('分析结果已保存至: %s', fullpath));
        msgbox(sprintf('分析结果已成功保存到:\n%s', fullpath), '导出成功', 'help');
    end

    function export_plots(~, ~)
        % 全局变量已在最外层作用域声明
        global analysis_results element_names;
        
        if isempty(analysis_results) || ~isfield(analysis_results, 'correlation_matrices')
            update_status('错误: 请先执行分析');
            msgbox('请先执行分析', '分析未完成', 'warn');
            return;
        end
        
        [filename, pathname] = uiputfile({'*.png'; '*.jpg'; '*.pdf'; '*.fig'}, '保存图表');
        if isequal(filename, 0)
            update_status('用户取消保存');
            return;
        end
        
        fullpath = fullfile(pathname, filename);
        
        % 创建并保存图表
        fig = create_comprehensive_plot(analysis_results, element_names);
        [~, ~, ext] = fileparts(filename);
        switch lower(ext)
            case '.png'
                print(fig, fullpath, '-dpng', '-r300');
            case '.jpg'
                print(fig, fullpath, '-djpeg', '-r300');
            case '.pdf'
                print(fig, fullpath, '-dpdf', '-r300');
            case '.fig'
                saveas(fig, fullpath, 'fig');
        end
        close(fig);
        
        update_status(sprintf('图表已保存至: %s', fullpath));
        msgbox(sprintf('图表已成功保存到:\n%s', fullpath), '导出成功', 'help');
    end

    % 快速操作回调函数
    function quick_analysis(~, ~)
        % 全局变量已在外部函数声明
        global data window_params;
        
        if isempty(data)
            % 如果没有数据，先生成示例数据
            generate_sample();
        end
        
        % 自动设置参数
        n_samples = size(data, 1);
        % 自动计算窗口参数
        if n_samples <= 30
            window_params.window_size = max(8, floor(n_samples * 0.7));
            window_params.step_size = max(2, floor(window_params.window_size * 0.4));
        elseif n_samples <= 100
            window_params.window_size = max(15, floor(n_samples * 0.4));
            window_params.step_size = max(5, floor(window_params.window_size * 0.3));
        else
            window_params.window_size = 30;
            window_params.step_size = 10;
        end
        
        % 确保窗口大小不超过样品数
        if window_params.window_size > n_samples
            window_params.window_size = n_samples;
        end
        
        % 确保步长不超过窗口大小
        if window_params.step_size > window_params.window_size
            window_params.step_size = window_params.window_size;
        end
        
        window_params.n_windows = max(1, floor((n_samples - window_params.window_size) / window_params.step_size) + 1);
        
        update_status(sprintf('自动窗口参数设置: 大小=%d, 步长=%d, 窗口数=%d', ...
                            window_params.window_size, window_params.step_size, window_params.n_windows));
        
        % 开始分析
        start_analysis([], []);
    end

    function show_help(~, ~)
        help_text = {
            '元素相关性分析系统使用帮助 (v5.0)'
            ''
            '基本流程:'
            '1. 导入数据或生成示例数据'
            '2. 设置窗口参数和分析参数'
            '3. 执行窗口化分析'
            '4. 查看分析结果'
            '5. 导出结果和图表'
            ''
            '新增功能:'
            '• 单个元素相关分析: 选择一个元素，查看所有高相关元素'
            '• 相关性强度分级: 强(≥0.8)、中等(0.6-0.8)、弱(0.4-0.6)'
            '• 稳定相关性对: 统计在50%以上窗口中出现的相关对'
            ''
            '功能说明:'
            '• 窗口化分析: 将数据分成多个窗口，分别计算相关性'
            '• 高相关性对: 显示相关系数超过阈值的元素对'
            '• 元素对分析: 详细分析任意两个元素的相关性'
            '• 单个元素分析: 查看某元素的所有相关元素及图解'
            '• 分析报告: 生成完整的分析总结报告'
            ''
            '技术支持: 地球化学数据分析工具'
            '版本: 5.0 (增强版)'
        };
        
        msgbox(help_text, '使用帮助', 'help');
    end

    function clear_data(~, ~)
        % 全局变量已在外部函数声明
        global data element_names period_data mineral_data window_params analysis_params analysis_results data_info_text status_text results_text;
        
        choice = questdlg('确定要清除所有数据和分析结果吗？', '确认清除', '是', '否', '否');
        if strcmp(choice, '是')
            data = [];
            element_names = {};
            period_data = [];
            mineral_data = {};
            window_params = struct('window_size', 10, 'step_size', 5, 'n_windows', 0);
            analysis_params = struct('correlation_threshold', 0.8, 'min_stability', 0.7);
            analysis_results = struct('correlation_matrices', {}, 'high_correlations', {}, 'stability_scores', {});
            data_info_text = '';
            status_text = [];
            results_text = [];
            update_status('所有数据已清除');
            update_data_info();
            update_results_info();
            msgbox('所有数据和分析结果已清除', '清除完成', 'help');
        end
    end

    % === 辅助函数实现 ===
    
    function [data, element_names, period_data, mineral_data] = load_data_file(fullpath)
        % 加载数据文件，支持期次和矿物类型
        % 全局变量已在最外层作用域声明
        [~, ~, ext] = fileparts(fullpath);
        try
            switch lower(ext)
                case '.csv'
                    % 读取CSV文件
                    % 尝试读取带标题的CSV
                    try
                        % 使用textscan读取，支持混合数据类型
                        fid = fopen(fullpath, 'r');
                        if fid == -1
                            error('无法打开文件');
                        end
                        
                        % 读取第一行作为标题
                        header_line = fgetl(fid);
                        headers = strsplit(header_line, ',');
                        
                        % 读取数据
                        formatSpec = repmat('%s', 1, length(headers));
                        raw_data = textscan(fid, formatSpec, 'Delimiter', ',', 'ReturnOnError', false);
                        fclose(fid);
                        
                        % 转换为单元格数组
                        raw_data = [raw_data{:}];
                        
                        % 处理数据
                        if size(raw_data, 1) > 0
                            % 提取期次数据（第一列）
                            period_data = cellfun(@str2double, raw_data(:, 1));
                            
                            % 提取矿物类型数据（第二列）
                            mineral_data = raw_data(:, 2);
                            
                            % 提取元素数据（从第三列开始）
                            numeric_data = zeros(size(raw_data, 1), size(raw_data, 2) - 2);
                            for i = 3:size(raw_data, 2)
                                numeric_data(:, i-2) = cellfun(@str2double, raw_data(:, i));
                            end
                            data = numeric_data;
                            
                            % 提取元素名称（从第三列标题开始）
                            if length(headers) >= 3
                                element_names = headers(3:end);
                            else
                                element_names = generate_element_names(size(data, 2));
                            end
                        else
                            % 如果没有数据行，使用旧方法
                            data = csvread(fullpath);
                            element_names = generate_element_names(size(data, 2));
                            period_data = 1:size(data, 1);
                            mineral_data = repmat({'Unknown'}, size(data, 1), 1);
                        end
                    catch
                        % 如果失败，使用旧方法
                        data = csvread(fullpath);
                        element_names = generate_element_names(size(data, 2));
                        period_data = 1:size(data, 1);
                        mineral_data = repmat({'Unknown'}, size(data, 1), 1);
                    end
                    
                case {'.xlsx', '.xls'}
                    % 读取Excel文件
                    try
                        % 尝试读取带标题的Excel
                        [num_data, text_data, raw_data] = xlsread(fullpath);
                        
                        if ~isempty(text_data) && size(text_data, 2) >= 2
                            % 有期次和矿物类型信息
                            if size(text_data, 1) > 1
                                % 第一列是期次
                                period_data = cellfun(@str2double, text_data(2:end, 1));
                                
                                % 第二列是矿物类型
                                mineral_data = text_data(2:end, 2);
                                
                                % 元素数据从第三列开始
                                if size(num_data, 2) >= size(text_data, 2) - 2
                                    data = num_data(:, 3:end);
                                else
                                    data = num_data;
                                end
                                
                                % 元素名称
                                if size(text_data, 2) >= 3
                                    element_names = text_data(1, 3:end);
                                else
                                    element_names = generate_element_names(size(data, 2));
                                end
                            else
                                % 格式不符合预期，使用旧方法
                                data = num_data;
                                element_names = generate_element_names(size(data, 2));
                                period_data = 1:size(data, 1);
                                mineral_data = repmat({'Unknown'}, size(data, 1), 1);
                            end
                        else
                            % 没有期次和矿物类型，使用旧方法
                            data = num_data;
                            element_names = generate_element_names(size(data, 2));
                            period_data = 1:size(data, 1);
                            mineral_data = repmat({'Unknown'}, size(data, 1), 1);
                        end
                    catch
                        % 如果失败，使用旧方法
                        data = xlsread(fullpath);
                        element_names = generate_element_names(size(data, 2));
                        period_data = 1:size(data, 1);
                        mineral_data = repmat({'Unknown'}, size(data, 1), 1);
                    end
                    
                case '.mat'
                    % 读取MAT文件
                    loaded_data = load(fullpath);
                    var_name = fieldnames(loaded_data);
                    
                    % 检查是否包含结构化数据
                    if isstruct(loaded_data.(var_name{1}))
                        struct_data = loaded_data.(var_name{1});
                        
                        % 尝试提取期次和矿物类型
                        if isfield(struct_data, 'period')
                            period_data = struct_data.period;
                        else
                            period_data = 1:size(struct_data.data, 1);
                        end
                        
                        if isfield(struct_data, 'mineral')
                            mineral_data = struct_data.mineral;
                        else
                            mineral_data = repmat({'Unknown'}, size(struct_data.data, 1), 1);
                        end
                        
                        if isfield(struct_data, 'data')
                            data = struct_data.data;
                        else
                            error('MAT文件中没有找到data字段');
                        end
                        
                        if isfield(struct_data, 'element_names')
                            element_names = struct_data.element_names;
                        else
                            element_names = generate_element_names(size(data, 2));
                        end
                    else
                        % 使用旧方法
                        data = loaded_data.(var_name{1});
                        element_names = generate_element_names(size(data, 2));
                        period_data = 1:size(data, 1);
                        mineral_data = repmat({'Unknown'}, size(data, 1), 1);
                    end
                    
                case '.txt'
                    % 读取文本文件
                    try
                        % 尝试读取带标题的文本文件
                        fid = fopen(fullpath, 'r');
                        if fid == -1
                            error('无法打开文件');
                        end
                        
                        % 读取第一行作为标题
                        header_line = fgetl(fid);
                        headers = strsplit(header_line, '\t');
                        
                        % 读取数据
                        formatSpec = repmat('%s', 1, length(headers));
                        raw_data = textscan(fid, formatSpec, 'Delimiter', '\t', 'ReturnOnError', false);
                        fclose(fid);
                        
                        % 转换为单元格数组
                        raw_data = [raw_data{:}];
                        
                        % 处理数据
                        if size(raw_data, 1) > 0
                            % 提取期次数据（第一列）
                            period_data = cellfun(@str2double, raw_data(:, 1));
                            
                            % 提取矿物类型数据（第二列）
                            mineral_data = raw_data(:, 2);
                            
                            % 提取元素数据（从第三列开始）
                            numeric_data = zeros(size(raw_data, 1), size(raw_data, 2) - 2);
                            for i = 3:size(raw_data, 2)
                                numeric_data(:, i-2) = cellfun(@str2double, raw_data(:, i));
                            end
                            data = numeric_data;
                            
                            % 提取元素名称（从第三列标题开始）
                            if length(headers) >= 3
                                element_names = headers(3:end);
                            else
                                element_names = generate_element_names(size(data, 2));
                            end
                        else
                            % 如果没有数据行，使用旧方法
                            data = dlmread(fullpath);
                            element_names = generate_element_names(size(data, 2));
                            period_data = 1:size(data, 1);
                            mineral_data = repmat({'Unknown'}, size(data, 1), 1);
                        end
                    catch
                        % 如果失败，使用旧方法
                        data = dlmread(fullpath);
                        element_names = generate_element_names(size(data, 2));
                        period_data = 1:size(data, 1);
                        mineral_data = repmat({'Unknown'}, size(data, 1), 1);
                    end
                    
                otherwise
                    error('不支持的文件格式: %s', ext);
            end
        catch ME
            error('文件读取失败: %s', ME.message);
        end
    end

    function [data, element_names, period_data, mineral_data] = generate_sample_data()
        % 生成示例数据，包含期次和矿物类型
        rng(42, 'twister');
        n_samples = 64;
        n_elements = 12;
        
        % 创建基础模式
        base_patterns = randn(n_samples, 4);
        data = zeros(n_samples, n_elements);
        
        % 定义元素分组
        group1 = 1:3;   % 强正相关
        group2 = 4:6;   % 中等负相关  
        group3 = 7:9;   % 弱正相关
        group4 = 10:12; % 随机
        
        % 生成分组数据
        data(:, group1) = repmat(base_patterns(:, 1), 1, length(group1)) + 0.1 * randn(n_samples, length(group1));
        data(:, group2) = repmat(-base_patterns(:, 2), 1, length(group2)) + 0.3 * randn(n_samples, length(group2));
        data(:, group3) = repmat(0.5 * base_patterns(:, 3), 1, length(group3)) + 0.5 * randn(n_samples, length(group3));
        data(:, group4) = randn(n_samples, length(group4));
        
        % 添加噪声和偏移
        data = data + 0.05 * randn(size(data));
        data = abs(data); % 确保正值
        data = data * 100; % 放大到合理范围
        
        element_names = generate_element_names(n_elements);
        
        % 生成期次数据（1-4期）
        period_data = zeros(n_samples, 1);
        period_sizes = [16, 20, 14, 14]; % 每期的样品数
        start_idx = 1;
        for p = 1:length(period_sizes)
            end_idx = start_idx + period_sizes(p) - 1;
            period_data(start_idx:end_idx) = p;
            start_idx = end_idx + 1;
        end
        
        % 生成矿物类型数据（常见硫化物矿物）
        mineral_types = {'Py', 'Apy', 'Gn', 'Sp', 'Ccp', 'Po', 'Bn', 'Tetra'};
        mineral_data = cell(n_samples, 1);
        
        % 按期次分配矿物类型
        start_idx = 1;
        for p = 1:length(period_sizes)
            end_idx = start_idx + period_sizes(p) - 1;
            n_minerals = min(3, period_sizes(p)); % 每期2-3种矿物
            period_minerals = mineral_types(randi(length(mineral_types), n_minerals, 1));
            
            % 在本期内分配矿物
            for i = start_idx:end_idx
                mineral_idx = randi(length(period_minerals));
                mineral_data{i} = period_minerals{mineral_idx};
            end
            
            start_idx = end_idx + 1;
        end
        
        % 为不同矿物类型添加元素浓度特征
        for i = 1:n_samples
            mineral = mineral_data{i};
            switch mineral
                case 'Py' % 黄铁矿 - Fe高
                    data(i, 1) = data(i, 1) * 1.5; % Fe
                case 'Apy' % 毒砂 - As高
                    data(i, 12) = data(i, 12) * 2.0; % As
                case 'Gn' % 方铅矿 - Pb高
                    data(i, 10) = data(i, 10) * 1.8; % Pb
                case 'Sp' % 闪锌矿 - Zn高
                    data(i, 3) = data(i, 3) * 1.6; % Zn
                case 'Ccp' % 黄铜矿 - Cu高
                    data(i, 2) = data(i, 2) * 1.7; % Cu
                case 'Po' % 磁黄铁矿 - Fe高，S高
                    data(i, 1) = data(i, 1) * 1.3; % Fe
                    % S元素可能不在当前数据集中，跳过S的修改
            end
        end
    end

    function names = generate_element_names(n_elements)
        % 生成元素名称 - 扩展版本，包含更多常用地球化学元素
        element_list = {'Fe', 'Cu', 'Zn', 'Al', 'Mg', 'Si', 'Ca', 'Na', 'K', 'Pb', ...
                       'Cd', 'Hg', 'Mn', 'Ni', 'Cr', 'Co', 'Sn', 'Ti', 'V', 'Mo', ...
                       'Ba', 'Sr', 'P', 'S', 'Cl', 'Br', 'I', 'Li', 'Be', 'B', ...
                       'C', 'N', 'O', 'F', 'Ne', 'Ar', 'Kr', 'Xe', 'Rb', 'Cs', ...
                       'Fr', 'Ra', 'Ac', 'Th', 'Pa', 'U', 'La', 'Ce', 'Pr', 'Nd', ...
                       'Pm', 'Sm', 'Eu', 'Gd', 'Tb', 'Dy', 'Ho', 'Er', 'Tm', 'Yb', ...
                       'Lu', 'Sc', 'Y', 'Zr', 'Hf', 'Nb', 'Ta', 'W', 'Re', 'Os', ...
                       'Ir', 'Pt', 'Au', 'Ag', 'Rh', 'Pd', 'Ru', 'Tc', 'Tc', 'In', ...
                       'Tl', 'Ge', 'As', 'Sb', 'Bi', 'Se', 'Te', 'Po', 'At'};
        names = cell(1, n_elements);
        for i = 1:n_elements
            if i <= length(element_list)
                names{i} = element_list{i};
            else
                % 使用更有意义的命名方式
                names{i} = sprintf('Elem_%d', i);
            end
        end
    end

    function data = validate_and_clean_data(data)
        % 数据验证和清理
        if isempty(data)
            error('数据为空');
        end
        
        % 处理缺失值
        data(isnan(data)) = 0;
        data(isinf(data)) = 0;
        
        % 检查数据有效性
        if all(data(:) == 0)
            error('数据全为零');
        end
    end

    function create_data_viewer()
        % 创建数据查看器 - 优化版本，增强稳定性和显示效果
        % 全局变量已在最外层作用域声明
        global data element_names period_data mineral_data;
        
        % 确保数据存在
        if isempty(data)
            msgbox('错误: 数据为空', '数据错误', 'error');
            return;
        end
        
        try
            fig = figure('Name', '数据查看器 - 完整信息', ...
                        'NumberTitle', 'off', ...
                        'MenuBar', 'none', ...
                        'ToolBar', 'none', ...
                        'Position', [150, 150, 1000, 700]);
            
            [n_samples, n_elements] = size(data);
            
            % 创建选项卡界面
            tab_group = uitabgroup('Parent', fig, 'Position', [50, 100, 900, 550]);
            
            % 元素数据选项卡
            data_tab = uitab(tab_group, 'Title', '元素数据');
            
            % 限制表格大小，避免过大导致显示问题
            max_display_rows = min(n_samples, 100);
            max_display_cols = min(n_elements, 20);
            
            display_data = data(1:max_display_rows, 1:max_display_cols);
            display_names = element_names(1:max_display_cols);
            
            uitable('Parent', data_tab, ...
                   'Position', [20, 20, 850, 480], ...
                   'Data', display_data, ...
                   'ColumnName', display_names, ...
                   'RowName', 'numbered', ...
                   'FontSize', 9, ...
                   'ColumnWidth', repmat({80}, 1, length(display_names)));
            
            % 元数据选项卡（期次和矿物类型）
            meta_tab = uitab(tab_group, 'Title', '样品元数据');
            
            % 准备元数据表格
            meta_data = cell(n_samples, 2);
            
            % 处理矿物数据
            if ~isempty(mineral_data) && length(mineral_data) >= n_samples
                meta_data(:, 1) = mineral_data(1:n_samples);
            else
                meta_data(:, 1) = repmat({'Unknown'}, n_samples, 1);
            end
            
            % 处理期次数据
            if ~isempty(period_data) && length(period_data) >= n_samples
                for i = 1:n_samples
                    meta_data{i, 2} = num2str(period_data(i));
                end
            else
                for i = 1:n_samples
                    meta_data{i, 2} = num2str(i);
                end
            end
            
            uitable('Parent', meta_tab, ...
                   'Position', [20, 20, 850, 480], ...
                   'Data', meta_data, ...
                   'ColumnName', {'矿物类型', '期次'}, ...
                   'RowName', 'numbered', ...
                   'FontSize', 9, ...
                   'ColumnWidth', {150, 80});
            
            % 统计信息选项卡
            stats_tab = uitab(tab_group, 'Title', '数据统计');
            
            % 计算基本统计信息
            stats_data = zeros(n_elements, 5); % 均值、标准差、最小值、最大值、中位数
            for i = 1:n_elements
                col_data = data(:, i);
                stats_data(i, 1) = mean(col_data);
                stats_data(i, 2) = std(col_data);
                stats_data(i, 3) = min(col_data);
                stats_data(i, 4) = max(col_data);
                stats_data(i, 5) = median(col_data);
            end
            
            stats_table_data = cell(n_elements, 6);
            for i = 1:n_elements
                stats_table_data{i, 1} = element_names{i};
                stats_table_data{i, 2} = sprintf('%.4f', stats_data(i, 1));
                stats_table_data{i, 3} = sprintf('%.4f', stats_data(i, 2));
                stats_table_data{i, 4} = sprintf('%.4f', stats_data(i, 3));
                stats_table_data{i, 5} = sprintf('%.4f', stats_data(i, 4));
                stats_table_data{i, 6} = sprintf('%.4f', stats_data(i, 5));
            end
            
            uitable('Parent', stats_tab, ...
                   'Position', [20, 20, 850, 480], ...
                   'Data', stats_table_data, ...
                   'ColumnName', {'元素', '均值', '标准差', '最小值', '最大值', '中位数'}, ...
                   'RowName', 'numbered', ...
                   'FontSize', 9, ...
                   'ColumnWidth', {80, 80, 80, 80, 80, 80});
            
            % 完整统计信息
            stats_str = sprintf('数据统计 - 样品数: %d, 元素数: %d', n_samples, n_elements);
            
            if ~isempty(period_data) && length(period_data) >= n_samples
                unique_periods = unique(period_data(1:n_samples));
                stats_str = [stats_str, sprintf(' | 期次数: %d (期次: %s)', length(unique_periods), num2str(unique_periods))];
            end
            
            if ~isempty(mineral_data) && length(mineral_data) >= n_samples
                unique_minerals = unique(mineral_data(1:n_samples));
                stats_str = [stats_str, sprintf(' | 矿物类型数: %d', length(unique_minerals))];
            end
            
            % 如果数据被截断，显示提示
            if n_samples > max_display_rows || n_elements > max_display_cols
                truncation_note = sprintf('注意: 数据已截断显示 (最大显示: %dx%d)', max_display_rows, max_display_cols);
                stats_str = [stats_str, newline, truncation_note];
            end
            
            uicontrol('Style', 'text', ...
                     'String', stats_str, ...
                     'Position', [50, 50, 800, 30], ...
                     'FontSize', 11, ...
                     'FontWeight', 'bold', ...
                     'HorizontalAlignment', 'left');
            
            % 关闭按钮
            uicontrol('Style', 'pushbutton', ...
                     'String', '关闭', ...
                     'Position', [850, 50, 100, 30], ...
                     'Callback', @(~,~) close(fig));
                     
        catch ME
            % 错误处理
            error_msg = sprintf('创建数据查看器时出错:\n%s', ME.message);
            msgbox(error_msg, '错误', 'error');
            update_status(error_msg);
        end
    end

    function results = perform_window_analysis_gui(data, element_names, window_params, analysis_params)
        % 执行窗口化分析
        n_elements = length(element_names);
        n_windows = window_params.n_windows;
        
        % 初始化结果存储
        results.correlation_matrices = zeros(n_elements, n_elements, n_windows);
        results.high_corr_pairs = cell(n_windows, 1);
        results.window_data = cell(n_windows, 1);
        
        % 创建进度窗口
        progress_fig = figure('Name', '分析进度', ...
                             'NumberTitle', 'off', ...
                             'MenuBar', 'none', ...
                             'ToolBar', 'none', ...
                             'Position', [400, 400, 400, 200]);
        
        progress_text = uicontrol('Style', 'text', ...
                                'String', '开始分析...', ...
                                'Position', [50, 120, 300, 30], ...
                                'FontSize', 11, ...
                                'FontWeight', 'bold');
        
        progress_bar_bg = uicontrol('Style', 'text', ...
                                  'String', '', ...
                                  'Position', [50, 80, 300, 20], ...
                                  'BackgroundColor', [0.8, 0.8, 0.8]);
        
        for win = 1:n_windows
            % 更新进度
            progress_str = sprintf('处理窗口 %d/%d', win, n_windows);
            set(progress_text, 'String', progress_str);
            
            % 更新进度条
            progress_width = floor(win / n_windows * 300);
            uicontrol('Style', 'text', ...
                     'String', '', ...
                     'Position', [50, 80, progress_width, 20], ...
                     'BackgroundColor', [0.2, 0.6, 1.0]);
            
            % 提取窗口数据
            window_data = extract_window_data(data, window_params, win);
            results.window_data{win} = window_data;
            
            % 计算相关性矩阵
            corr_matrix = calculate_correlation_matrix(window_data);
            
            % 确保相关性矩阵维度匹配
            if size(corr_matrix, 1) == size(results.correlation_matrices, 1) && ...
               size(corr_matrix, 2) == size(results.correlation_matrices, 2)
                results.correlation_matrices(:, :, win) = corr_matrix;
            else
                % 如果维度不匹配，动态调整结果矩阵大小
                warning('窗口 %d 的相关性矩阵维度不匹配，调整结果矩阵大小', win);
                current_size = size(results.correlation_matrices);
                new_size = max(current_size(1), size(corr_matrix, 1));
                
                % 创建新的更大的矩阵
                temp_matrix = zeros(new_size, new_size, n_windows);
                temp_matrix(1:current_size(1), 1:current_size(2), :) = results.correlation_matrices;
                
                % 更新结果矩阵
                results.correlation_matrices = temp_matrix;
                results.correlation_matrices(:, :, win) = corr_matrix;
            end
            
            % 提取高相关性对
            [high_pairs, corr_values] = extract_high_correlation_pairs(...
                corr_matrix, element_names, analysis_params.correlation_threshold);
            
            % 确保数据结构正确
            if ~isempty(high_pairs)
                results.high_corr_pairs{win} = struct('pairs', {high_pairs}, 'values', corr_values);
            else
                results.high_corr_pairs{win} = struct('pairs', {{}}, 'values', []);
            end
            
            drawnow;
        end
        
        close(progress_fig);
    end

    function window_data = extract_window_data(data, params, win)
        % 提取窗口数据
        start_idx = (win-1) * params.step_size + 1;
        end_idx = min(start_idx + params.window_size - 1, size(data, 1));
        window_data = data(start_idx:end_idx, :);
    end

    function corr_matrix = calculate_correlation_matrix(data)
        % 计算相关性矩阵
        [n, p] = size(data);
        corr_matrix = zeros(p);
        for i = 1:p
            for j = i:p
                if i == j
                    corr_matrix(i, j) = 1.0;
                else
                    r = manual_corr(data(:, i), data(:, j));
                    corr_matrix(i, j) = r;
                    corr_matrix(j, i) = r;
                end
            end
        end
    end

    function r = manual_corr(x, y)
        % 手动计算相关系数
        n = length(x);
        if n < 2
            r = 0;
            return;
        end
        
        x_norm = x - mean(x);
        y_norm = y - mean(y);
        
        numerator = sum(x_norm .* y_norm);
        denominator = sqrt(sum(x_norm.^2) * sum(y_norm.^2));
        
        if denominator == 0
            r = 0;
        else
            r = numerator / denominator;
        end
    end

    function [high_pairs, corr_values] = extract_high_correlation_pairs(corr_matrix, names, threshold)
        % 提取高相关性对
        n_elements = length(names);
        pairs = {};
        values = [];
        for i = 1:n_elements
            for j = i+1:n_elements
                if abs(corr_matrix(i, j)) > threshold
                    pairs{end+1} = sprintf('%s-%s', names{i}, names{j});
                    values(end+1) = corr_matrix(i, j);
                end
            end
        end
        if ~isempty(values)
            [corr_values, idx] = sort(values, 'descend');
            high_pairs = pairs(idx);
        else
            high_pairs = {};
            corr_values = [];
        end
    end

    function create_progress_monitor()
        % 创建进度监控器
        % 全局变量已在最外层作用域声明
        global analysis_results element_names;
        
        fig = figure('Name', '分析进度监控', ...
                    'NumberTitle', 'off', ...
                    'MenuBar', 'none', ...
                    'ToolBar', 'none', ...
                    'Position', [200, 200, 800, 500]);
        
        n_windows = size(analysis_results.correlation_matrices, 3);
        n_elements = length(element_names);
        
        % 相关性演化图
        subplot(2, 2, 1);
        max_corrs = zeros(1, n_windows);
        mean_corrs = zeros(1, n_windows);
        for win = 1:n_windows
            corr_mat = analysis_results.correlation_matrices(:, :, win);
            triu_corr = corr_mat(triu(true(n_elements), 1));
            max_corrs(win) = max(abs(triu_corr));
            mean_corrs(win) = mean(abs(triu_corr));
        end
        plot(1:n_windows, max_corrs, 'ro-', 'LineWidth', 2);
        hold on;
        plot(1:n_windows, mean_corrs, 'bs-', 'LineWidth', 2);
        title('相关性演化趋势');
        xlabel('窗口序号');
        ylabel('相关系数');
        legend('最大相关', '平均相关', 'Location', 'best');
        grid on;
        
        % 高相关性对数量
        subplot(2, 2, 2);
        n_high_pairs = zeros(1, n_windows);
        for win = 1:n_windows
            if ~isempty(analysis_results.high_corr_pairs{win}) && isfield(analysis_results.high_corr_pairs{win}, 'values')
                n_high_pairs(win) = numel(analysis_results.high_corr_pairs{win}.values);
            else
                n_high_pairs(win) = 0;
            end
        end
        bar(1:n_windows, n_high_pairs, 'FaceColor', [0.3, 0.7, 0.3]);
        title('高相关性对数量');
        xlabel('窗口序号');
        ylabel('数量');
        grid on;
        
        % 当前窗口相关性矩阵
        subplot(2, 2, 3);
        current_corr = analysis_results.correlation_matrices(:, :, end);
        imagesc(current_corr, [-1, 1]);
        colorbar;
        title('最终相关性矩阵');
        set(gca, 'XTick', 1:n_elements, 'YTick', 1:n_elements, ...
                'XTickLabel', element_names, 'YTickLabel', element_names);
        xtickangle(45);
        
        % 统计信息 - 优化显示
        subplot(2, 2, 4);
        axis off;
        total_high_pairs = sum(n_high_pairs);
        
        % 强度分布统计
        [strong, medium, weak] = count_correlation_strengths();
        
        text(0.1, 0.9, '分析统计:', 'FontSize', 12, 'FontWeight', 'bold');
        text(0.1, 0.7, sprintf('分析窗口: %d', n_windows), 'FontSize', 10);
        text(0.1, 0.6, sprintf('元素数量: %d', n_elements), 'FontSize', 10);
        text(0.1, 0.5, sprintf('高相关性对总数: %d', total_high_pairs), 'FontSize', 10);
        text(0.1, 0.4, sprintf('强度分布: 强(%d) 中等(%d) 弱(%d)', strong, medium, weak), 'FontSize', 10);
        text(0.1, 0.3, sprintf('平均每窗口: %.1f对', mean(n_high_pairs)), 'FontSize', 10);
        text(0.1, 0.2, sprintf('最强相关性: %.3f', max_corrs(end)), 'FontSize', 10);
        
        % 关闭按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '关闭', ...
                 'Position', [350, 20, 100, 30], ...
                 'Callback', @(~,~) close(fig));
    end

    function create_high_corr_viewer()
        % 创建高相关性查看器 - 优化显示
        % 全局变量已在最外层作用域声明
        global analysis_results;
        
        fig = figure('Name', '高相关性元素对', ...
                    'NumberTitle', 'off', ...
                    'MenuBar', 'none', ...
                    'ToolBar', 'none', ...
                    'Position', [200, 200, 700, 600]);
        
        % 收集所有高相关性对并添加强度分级
        all_pairs = {};
        all_values = [];
        all_windows = [];
        all_strength = {};
        
        for win = 1:length(analysis_results.high_corr_pairs)
            if ~isempty(analysis_results.high_corr_pairs{win}) && isfield(analysis_results.high_corr_pairs{win}, 'values')
                pairs_data = analysis_results.high_corr_pairs{win};
                for i = 1:numel(pairs_data.values)
                    all_pairs{end+1} = pairs_data.pairs{i};
                    corr_val = pairs_data.values(i);
                    all_values(end+1) = corr_val;
                    all_windows(end+1) = win;
                    
                    % 强度分级
                    if abs(corr_val) >= 0.8
                        all_strength{end+1} = '强';
                    elseif abs(corr_val) >= 0.6
                        all_strength{end+1} = '中等';
                    else
                        all_strength{end+1} = '弱';
                    end
                end
            end
        end
        
        if isempty(all_pairs)
            uicontrol('Style', 'text', ...
                     'String', '未发现高相关性元素对', ...
                     'Position', [50, 200, 600, 100], ...
                     'FontSize', 14, ...
                     'FontWeight', 'bold', ...
                     'HorizontalAlignment', 'center');
            return;
        end
        
        % 按相关系数绝对值排序
        [sorted_values, idx] = sort(abs(all_values), 'descend');
        all_pairs = all_pairs(idx);
        all_values = all_values(idx);
        all_windows = all_windows(idx);
        all_strength = all_strength(idx);
        
        % 创建表格显示
        table_data = cell(length(all_pairs), 4);
        for i = 1:length(all_pairs)
            table_data{i, 1} = all_pairs{i};
            table_data{i, 2} = sprintf('%.3f', all_values(i));
            table_data{i, 3} = all_strength{i};
            table_data{i, 4} = sprintf('%d', all_windows(i));
        end
        
        uitable('Parent', fig, ...
               'Position', [50, 100, 600, 450], ...
               'Data', table_data, ...
               'ColumnName', {'元素对', '相关系数', '强度', '窗口'}, ...
               'ColumnWidth', {200, 100, 80, 80});
        
        % 统计信息 - 优化
        uicontrol('Style', 'text', ...
                 'String', sprintf('共发现 %d 个高相关性对 (强: %d, 中等: %d, 弱: %d)', ...
                                 length(all_pairs), ...
                                 sum(strcmp(all_strength, '强')), ...
                                 sum(strcmp(all_strength, '中等')), ...
                                 sum(strcmp(all_strength, '弱'))), ...
                 'Position', [50, 50, 450, 30], ...
                 'FontSize', 11, ...
                 'FontWeight', 'bold', ...
                 'HorizontalAlignment', 'left');
        
        % 关闭按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '关闭', ...
                 'Position', [550, 50, 100, 30], ...
                 'Callback', @(~,~) close(fig));
    end

    function create_element_pair_selector()
        % 创建元素对选择器
        % 全局变量已在最外层作用域声明
        global element_names;
        
        fig = figure('Name', '选择元素对进行分析', ...
                    'NumberTitle', 'off', ...
                    'MenuBar', 'none', ...
                    'ToolBar', 'none', ...
                    'Position', [300, 200, 450, 400]);
        
        uicontrol('Style', 'text', ...
                 'String', '请选择两个元素进行分析:', ...
                 'Position', [50, 330, 350, 30], ...
                 'FontSize', 14, ...
                 'FontWeight', 'bold', ...
                 'HorizontalAlignment', 'center');
        
        % 元素1选择
        uicontrol('Style', 'text', ...
                 'String', '元素1:', ...
                 'Position', [50, 280, 80, 25], ...
                 'FontSize', 12, ...
                 'FontWeight', 'bold', ...
                 'HorizontalAlignment', 'left');
        
        elem1_popup = uicontrol('Style', 'popupmenu', ...
                              'String', element_names, ...
                              'Position', [140, 280, 250, 30], ...
                              'FontSize', 11, ...
                              'BackgroundColor', 'white');
        
        % 元素2选择
        uicontrol('Style', 'text', ...
                 'String', '元素2:', ...
                 'Position', [50, 230, 80, 25], ...
                 'FontSize', 12, ...
                 'FontWeight', 'bold', ...
                 'HorizontalAlignment', 'left');
        
        elem2_popup = uicontrol('Style', 'popupmenu', ...
                              'String', element_names, ...
                              'Position', [140, 230, 250, 30], ...
                              'FontSize', 11, ...
                              'BackgroundColor', 'white');
        
        % 显示当前选择的元素
        selection_text = uicontrol('Style', 'text', ...
                                 'String', '当前选择: ', ...
                                 'Position', [50, 180, 350, 25], ...
                                 'FontSize', 11, ...
                                 'HorizontalAlignment', 'center', ...
                                 'ForegroundColor', [0.2, 0.4, 0.8]);
        
        % 更新选择显示的函数
        function update_selection_display()
            idx1 = get(elem1_popup, 'Value');
            idx2 = get(elem2_popup, 'Value');
            elem1 = element_names{idx1};
            elem2 = element_names{idx2};
            
            if idx1 == idx2
                set(selection_text, 'String', '错误: 请选择两个不同的元素', ...
                   'ForegroundColor', [0.8, 0.2, 0.2]);
            else
                set(selection_text, 'String', sprintf('当前选择: %s - %s', elem1, elem2), ...
                   'ForegroundColor', [0.2, 0.6, 0.2]);
            end
        end
        
        % 为弹出菜单添加回调
        set(elem1_popup, 'Callback', @(~,~) update_selection_display());
        set(elem2_popup, 'Callback', @(~,~) update_selection_display());
        
        % 随机选择按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '随机选择一对', ...
                 'Position', [50, 130, 150, 30], ...
                 'FontSize', 10, ...
                 'Callback', @random_select);
        
        function random_select(~, ~)
            n = length(element_names);
            idx1 = randi(n);
            idx2 = randi(n);
            while idx2 == idx1
                idx2 = randi(n);
            end
            set(elem1_popup, 'Value', idx1);
            set(elem2_popup, 'Value', idx2);
            update_selection_display();
        end
        
        % 分析按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '开始分析', ...
                 'Position', [80, 70, 120, 35], ...
                 'FontSize', 12, ...
                 'FontWeight', 'bold', ...
                 'Callback', @analyze_pair);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '关闭', ...
                 'Position', [250, 70, 120, 35], ...
                 'FontSize', 12, ...
                 'Callback', @(~,~) close(fig));
        
        function analyze_pair(~, ~)
            idx1 = get(elem1_popup, 'Value');
            idx2 = get(elem2_popup, 'Value');
            
            if idx1 == idx2
                msgbox('请选择两个不同的元素', '错误', 'error');
                return;
            end
            
            close(fig);
            create_element_pair_analysis(idx1, idx2);
        end
        
        % 初始显示
        update_selection_display();
    end

    % 新增：单个元素选择器
    function create_single_element_selector()
        % 全局变量已在最外层作用域声明
        global element_names;
        
        fig = figure('Name', '选择单个元素进行相关分析', ...
                    'NumberTitle', 'off', ...
                    'MenuBar', 'none', ...
                    'ToolBar', 'none', ...
                    'Position', [300, 200, 450, 350], ...
                    'Color', [0.96, 0.96, 0.96]);
        
        uicontrol('Style', 'text', ...
                 'String', '请选择一个元素查看其相关元素:', ...
                 'Position', [50, 290, 350, 30], ...
                 'FontSize', 14, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'center');
        
        % 元素选择
        uicontrol('Style', 'text', ...
                 'String', '目标元素:', ...
                 'Position', [50, 240, 80, 25], ...
                 'FontSize', 12, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'left');
        
        elem_popup = uicontrol('Style', 'popupmenu', ...
                              'String', element_names, ...
                              'Position', [140, 240, 250, 30], ...
                              'FontSize', 11, ...
                              'BackgroundColor', 'white');
        
        % 相关性阈值调整
        uicontrol('Style', 'text', ...
                 'String', '相关系数阈值:', ...
                 'Position', [50, 190, 100, 25], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'left');
        
        threshold_slider = uicontrol('Style', 'slider', ...
                                    'Min', 0.3, 'Max', 0.9, 'Value', 0.6, ...
                                    'Position', [160, 190, 200, 25], ...
                                    'Callback', @update_threshold_display);
        
        threshold_text = uicontrol('Style', 'text', ...
                                  'String', '0.60', ...
                                  'Position', [370, 190, 50, 25], ...
                                  'FontSize', 11, ...
                                  'BackgroundColor', [0.96, 0.96, 0.96], ...
                                  'HorizontalAlignment', 'center');
        
        % 更新阈值显示
        function update_threshold_display(~, ~)
            threshold = get(threshold_slider, 'Value');
            set(threshold_text, 'String', sprintf('%.2f', threshold));
        end
        
        % 随机选择按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '随机选择', ...
                 'Position', [50, 130, 120, 30], ...
                 'FontSize', 10, ...
                 'Callback', @random_select);
        
        function random_select(~, ~)
            n = length(element_names);
            idx = randi(n);
            set(elem_popup, 'Value', idx);
        end
        
        % 分析按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '开始分析', ...
                 'Position', [80, 70, 120, 35], ...
                 'FontSize', 12, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.6, 0.2, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @analyze_single_element);
        
        uicontrol('Style', 'pushbutton', ...
                 'String', '关闭', ...
                 'Position', [250, 70, 120, 35], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.8, 0.2, 0.2], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @(~,~) close(fig));
        
        function analyze_single_element(~, ~)
            idx = get(elem_popup, 'Value');
            threshold = get(threshold_slider, 'Value');
            close(fig);
            create_single_element_correlation_plot(idx, threshold);
        end
        
        % 初始更新阈值显示
        update_threshold_display([], []);
    end

    % 新增：单个元素相关分析图解生成
    function create_single_element_correlation_plot(target_idx, threshold)
        % 全局变量已在外部函数声明 - 增强稳定性版本
        global data element_names analysis_results;
        
        % 确保全局变量存在
        if ~exist('element_names', 'var') || isempty(element_names)
            msgbox('错误: 元素名称数据缺失', '数据错误', 'error');
            return;
        end
        
        if ~exist('analysis_results', 'var') || isempty(analysis_results)
            msgbox('错误: 分析结果数据缺失', '数据错误', 'error');
            return;
        end
        
        if ~isfield(analysis_results, 'correlation_matrices')
            msgbox('错误: 相关性矩阵数据缺失', '数据错误', 'error');
            return;
        end
        
        if ~exist('data', 'var') || isempty(data)
            msgbox('错误: 原始数据缺失', '数据错误', 'error');
            return;
        end
        
        try
            target_elem = element_names{target_idx};
            n_elements = length(element_names);
            n_windows = size(analysis_results.correlation_matrices, 3);
            
            % 计算目标元素与所有其他元素的平均相关性
            corr_with_target = zeros(1, n_elements);
            corr_stability = zeros(1, n_elements); % 稳定性：标准差的倒数（越小越稳定）
            window_corrs = zeros(n_windows, n_elements); % 各窗口相关性
            
            for elem_idx = 1:n_elements
                if elem_idx == target_idx
                    corr_with_target(elem_idx) = 1.0;
                    corr_stability(elem_idx) = Inf;
                    window_corrs(:, elem_idx) = 1.0;
                    continue;
                end
                
                % 提取所有窗口中该元素对的相关性
                elem_corrs = zeros(1, n_windows);
                for win = 1:n_windows
                    % 添加边界检查，避免索引越界
                    if target_idx <= size(analysis_results.correlation_matrices, 1) && ...
                       elem_idx <= size(analysis_results.correlation_matrices, 2) && ...
                       win <= size(analysis_results.correlation_matrices, 3)
                        elem_corrs(win) = analysis_results.correlation_matrices(target_idx, elem_idx, win);
                    else
                        elem_corrs(win) = 0; % 索引越界时使用默认值
                    end
                end
                
                window_corrs(:, elem_idx) = elem_corrs;
                corr_with_target(elem_idx) = mean(elem_corrs);
                % 避免除以零
                std_val = std(elem_corrs);
                if std_val > 0
                    corr_stability(elem_idx) = 1 / std_val; % 标准差越小，稳定性越高
                else
                    corr_stability(elem_idx) = Inf;
                end
            end
            
            % 筛选高相关元素（排除自身）
            [sorted_corrs, sorted_idx] = sort(abs(corr_with_target), 'descend');
            high_corr_idx = sorted_idx(abs(corr_with_target(sorted_idx)) >= threshold & sorted_idx ~= target_idx);
            
            % 确保高相关元素索引有效
            valid_high_corr_idx = high_corr_idx(high_corr_idx <= n_elements);
            high_corr_names = element_names(valid_high_corr_idx);
            high_corr_values = corr_with_target(valid_high_corr_idx);
            high_corr_stability = corr_stability(valid_high_corr_idx);
            
            % 创建综合分析图
            fig = figure('Name', sprintf('%s 相关元素分析', target_elem), ...
                        'NumberTitle', 'off', ...
                        'Position', [100, 100, 1100, 800]);
            
            % 1. 相关性排序柱状图（含强度分级）
            subplot(2, 3, 1);
            if ~isempty(valid_high_corr_idx)
                % 为柱状图分配颜色（按相关性强度）
                bar_colors = zeros(length(high_corr_values), 3);
                strength_labels = cell(length(high_corr_values), 1);
                
                for i = 1:length(high_corr_values)
                    corr_val = high_corr_values(i);
                    if abs(corr_val) >= 0.8
                        bar_colors(i, :) = [0.8, 0.2, 0.2]; % 红色-强相关
                        strength_labels{i} = '强';
                    elseif abs(corr_val) >= 0.6
                        bar_colors(i, :) = [0.9, 0.6, 0.2]; % 橙色-中等相关
                        strength_labels{i} = '中等';
                    else
                        bar_colors(i, :) = [0.3, 0.7, 0.3]; % 绿色-弱相关
                        strength_labels{i} = '弱';
                    end
                end
                
                h = bar(high_corr_values);
                % 设置条形颜色
                if isfield(h, 'CData') && ~isempty(h.CData)
                    % 新版本MATLAB
                    for i = 1:min(length(h.CData), length(bar_colors))
                        h.CData(i, :) = bar_colors(i, :);
                    end
                else
                    % 旧版本MATLAB
                    try
                        set(h, 'FaceColor', 'flat', 'CData', bar_colors);
                    catch
                        % 如果设置颜色失败，使用默认颜色
                        warning('无法设置条形颜色，使用默认颜色');
                    end
                end
                
                % 设置X轴标签，避免使用XTickAngle属性
                set(gca, 'XTickLabel', high_corr_names);
                % 使用更兼容的方式旋转标签
                try
                    % 尝试使用更兼容的方式
                    if exist('rotateXLabels', 'builtin')
                        rotateXLabels(gca, 45);
                    else
                        % 尝试使用其他方法
                        try
                            set(gca, 'XTickLabelRotation', 45);
                        catch
                            % 如果所有方法都失败，至少保证基本功能
                            warning('无法旋转X轴标签，但不影响分析结果');
                        end
                    end
                catch
                    warning('无法旋转X轴标签，但不影响分析结果');
                end
                
                ylabel('平均相关系数');
                title(sprintf('%s 高相关元素排序 (阈值=%.2f)', target_elem, threshold));
                grid on;
                ylim([-1.1, 1.1]);
                
                % 添加强度标签
                for i = 1:length(high_corr_values)
                    text(i, high_corr_values(i) + sign(high_corr_values(i))*0.02, ...
                         strength_labels{i}, 'HorizontalAlignment', 'center', ...
                         'FontWeight', 'bold', 'FontSize', 9);
                end
                
                % 添加参考线
                hold on;
                plot([0, length(high_corr_values)+1], [threshold, threshold], 'k--', 'LineWidth', 1, 'Color', [0.5, 0.5, 0.5]);
                plot([0, length(high_corr_values)+1], [-threshold, -threshold], 'k--', 'LineWidth', 1, 'Color', [0.5, 0.5, 0.5]);
                hold off;
            else
                text(0.5, 0.5, '无高相关元素', 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'middle', 'FontSize', 14, 'FontWeight', 'bold');
                axis off;
                title(sprintf('%s 相关元素分析 (阈值=%.2f)', target_elem, threshold));
            end
            
            % 2. 目标元素与top3高相关元素的散点图矩阵
            subplot(2, 3, 2);
            if length(valid_high_corr_idx) >= 1
                top_idx = valid_high_corr_idx(1:min(3, length(valid_high_corr_idx)));
                
                % 确保索引有效
                valid_top_idx = top_idx(top_idx <= size(data, 2));
                if ~isempty(valid_top_idx)
                    scatter_data = [data(:, target_idx), data(:, valid_top_idx)];
                    scatter_names = {target_elem, element_names{valid_top_idx}};
                    
                    % 创建散点图矩阵（只显示目标元素与其他元素的散点图）
                    for i = 2:size(scatter_data, 2)
                        ax = subplot(2, 3, 2 + (i-2));
                        scatter(scatter_data(:, 1), scatter_data(:, i), 30, 'filled');
                        xlabel(scatter_names{1});
                        ylabel(scatter_names{i});
                        corr_val = manual_corr(scatter_data(:, 1), scatter_data(:, i));
                        title(sprintf('r=%.3f', corr_val));
                        grid on;
                        axis equal;
                    end
                else
                    text(0.5, 0.5, '无有效高相关元素', 'HorizontalAlignment', 'center', ...
                         'VerticalAlignment', 'middle', 'FontSize', 12);
                    axis off;
                    title('散点图分析');
                end
            else
                text(0.5, 0.5, '无高相关元素', 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'middle', 'FontSize', 12);
                axis off;
                title('散点图分析');
            end
            
            % 3. 相关性热力图（目标元素与所有元素）
            subplot(2, 3, 5);
            heatmap_data = corr_with_target';
            imagesc(heatmap_data, [-1, 1]);
            colorbar;
            title(sprintf('%s 与所有元素的平均相关性', target_elem));
            
            % 设置X轴标签，避免使用XTickAngle属性
            set(gca, 'XTick', 1:n_elements, 'XTickLabel', element_names);
            
            % 使用更兼容的方式旋转标签
            try
                if exist('rotateXLabels', 'builtin')
                    rotateXLabels(gca, 45);
                else
                    try
                        set(gca, 'XTickLabelRotation', 45);
                    catch
                        warning('无法旋转X轴标签，但不影响分析结果');
                    end
                end
            catch
                warning('无法旋转X轴标签，但不影响分析结果');
            end
            
            set(gca, 'YTick', [1], 'YTickLabel', {target_elem});
            
            % 添加相关性数值标签
            for i = 1:n_elements
                text(i, 1, sprintf('%.2f', heatmap_data(i)), ...
                     'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
                     'FontWeight', 'bold', 'Color', 'white');
            end
            
            % 4. 相关性演化趋势（top2高相关元素）
            subplot(2, 3, 6);
            if length(valid_high_corr_idx) >= 1
                for i = 1:min(2, length(valid_high_corr_idx))
                    elem_idx = valid_high_corr_idx(i);
                    % 确保索引有效
                    if elem_idx <= size(window_corrs, 2)
                        plot(1:n_windows, window_corrs(:, elem_idx), ...
                             'LineWidth', 2, 'DisplayName', element_names{elem_idx});
                        hold on;
                    end
                end
                xlabel('窗口序号');
                ylabel('相关系数');
                title('相关性演化趋势');
                legend('Location', 'best');
                grid on;
                ylim([-1.1, 1.1]);
                % 添加阈值线
                plot([1, n_windows], [threshold, threshold], 'k--', 'LineWidth', 1, 'Color', [0.5, 0.5, 0.5]);
                plot([1, n_windows], [-threshold, -threshold], 'k--', 'LineWidth', 1, 'Color', [0.5, 0.5, 0.5]);
            else
                text(0.5, 0.5, '无高相关元素', 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'middle', 'FontSize', 12);
                axis off;
                title('相关性演化趋势');
            end
            
            % 5. 统计信息面板 - 使用更简洁的布局
            subplot(2, 3, 3);
            axis off;
            
            % 创建一个紧凑的总结表格，使用单一文本对象
            summary_content = {sprintf('%s 分析总结', target_elem); ''; ...
                              sprintf('阈值: %.2f', threshold); ...
                              sprintf('高相关数: %d', length(valid_high_corr_idx))};
            
            if ~isempty(valid_high_corr_idx)
                [max_corr_val, max_corr_idx] = max(abs(high_corr_values));
                [max_stab_val, max_stab_idx] = max(high_corr_stability);
                
                summary_content{end+1} = '';
                summary_content{end+1} = sprintf('最强: %s (%.3f)', ...
                                              high_corr_names{max_corr_idx}, high_corr_values(max_corr_idx));
                summary_content{end+1} = sprintf('最稳: %s (%.2f)', ...
                                              high_corr_names{max_stab_idx}, high_corr_stability(max_stab_idx));
            end
            
            % 使用单一文本对象显示，让MATLAB自动处理换行
            text(0.1, 0.9, summary_content, 'FontSize', 10, 'VerticalAlignment', 'top', 'FontWeight', 'bold');
            
            % 6. 高相关元素详细信息表格 - 使用更简洁的布局
            subplot(2, 3, 4);
            axis off;
            
            if ~isempty(valid_high_corr_idx)
                % 创建一个简洁的详细信息列表
                detail_list = {'高相关元素详情:'; ''};
                
                % 只显示前3个最重要的元素（相关性最强的）
                [~, top_idx] = sort(abs(high_corr_values), 'descend');
                top_idx = top_idx(1:min(3, length(top_idx)));
                
                for i = 1:length(top_idx)
                    idx = top_idx(i);
                    corr_val = high_corr_values(idx);
                    
                    % 简化的强度表示
                    if abs(corr_val) >= 0.8
                        strength = '强';
                    elseif abs(corr_val) >= 0.6
                        strength = '中';
                    else
                        strength = '弱';
                    end
                    
                    % 使用更简洁的格式
                    detail_list{end+1} = sprintf('%s: %.3f (%s, 稳%.2f)', ...
                                              high_corr_names{idx}, corr_val, ...
                                              strength, high_corr_stability(idx));
                end
                
                % 只在有更多元素时显示提示
                if length(high_corr_names) > 3
                    detail_list{end+1} = '';
                    detail_list{end+1} = sprintf('...等%d个元素', length(high_corr_names));
                end
                
                % 使用单一文本对象显示所有信息
                text(0.1, 0.9, detail_list, 'FontSize', 9, 'VerticalAlignment', 'top', 'FontWeight', 'bold');
            else
                % 使用Color属性替代ForegroundColor，确保兼容性
                text(0.5, 0.5, '无满足阈值的高相关元素', 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'middle', 'FontSize', 12, 'Color', [0.8, 0.2, 0.2]);
            end
            
            % 导出按钮
            uicontrol('Style', 'pushbutton', ...
                     'String', '导出图表', ...
                     'Position', [950, 20, 120, 35], ...
                     'FontSize', 11, ...
                     'BackgroundColor', [0.2, 0.6, 0.8], ...
                     'ForegroundColor', 'white', ...
                     'Callback', @export_single_element_plot);
            
            % 定义导出回调函数（匿名函数）
            export_single_element_plot = @(~,~)export_plot_callback(fig, target_elem);
            
        catch ME
            % 错误处理
            error_msg = sprintf('创建单元素相关分析图表时出错:\n%s', ME.message);
            msgbox(error_msg, '错误', 'error');
            update_status(error_msg);
        end
    end

    function create_element_pair_analysis(idx1, idx2)
        % 创建元素对详细分析 - 优化图表配色和信息展示
        % 全局变量已在外部函数声明
        global data element_names analysis_results;
        
        fig = figure('Name', sprintf('%s-%s 详细分析', element_names{idx1}, element_names{idx2}), ...
                    'NumberTitle', 'off', ...
                    'Position', [100, 100, 1000, 700]);
        
        elem1 = element_names{idx1};
        elem2 = element_names{idx2};
        
        % 1. 散点图（优化配色和样式）
        subplot(2, 3, 1);
        scatter(data(:, idx1), data(:, idx2), 50, [0.2, 0.6, 0.8], 'filled');
        xlabel(elem1);
        ylabel(elem2);
        overall_corr = manual_corr(data(:, idx1), data(:, idx2));
        title(sprintf('散点图 (整体r=%.3f)', overall_corr));
        grid on;
        % 添加趋势线
        p = polyfit(data(:, idx1), data(:, idx2), 1);
        hold on;
        plot(data(:, idx1), polyval(p, data(:, idx1)), 'r--', 'LineWidth', 2);
        hold off;
        
        % 2. 相关性演化（优化线条样式）
        subplot(2, 3, 2);
        n_windows = size(analysis_results.correlation_matrices, 3);
        window_corrs = zeros(1, n_windows);
        for win = 1:n_windows
            window_corrs(win) = analysis_results.correlation_matrices(idx1, idx2, win);
        end
        plot(1:n_windows, window_corrs, 'bo-', 'LineWidth', 2, 'MarkerFaceColor', 'b');
        title('窗口化相关性演化');
        xlabel('窗口序号');
        ylabel('相关系数');
        grid on;
        ylim([-1.1, 1.1]);
        % 添加平均值线
        mean_corr = mean(window_corrs);
        hold on;
        plot([1, n_windows], [mean_corr, mean_corr], 'r--', 'LineWidth', 1.5, 'DisplayName', sprintf('平均r=%.3f', mean_corr));
        legend('Location', 'best');
        hold off;
        
        % 3. 含量序列（优化配色）
        subplot(2, 3, 3);
        plot(1:size(data, 1), data(:, idx1), 'r-', 'LineWidth', 1.5, 'DisplayName', elem1);
        hold on;
        plot(1:size(data, 1), data(:, idx2), 'b-', 'LineWidth', 1.5, 'DisplayName', elem2);
        xlabel('样品序号');
        ylabel('含量');
        title('元素含量序列对比');
        legend('Location', 'best');
        grid on;
        
        % 4. 统计信息对比（优化配色）
        subplot(2, 3, 4);
        stats1 = [mean(data(:, idx1)), std(data(:, idx1)), min(data(:, idx1)), max(data(:, idx1))];
        stats2 = [mean(data(:, idx2)), std(data(:, idx2)), min(data(:, idx2)), max(data(:, idx2))];
        x = 1:4;
        width = 0.35;
        bar(x - width/2, stats1, width, 'FaceColor', [0.8, 0.2, 0.2], 'FaceAlpha', 0.8);
        hold on;
        bar(x + width/2, stats2, width, 'FaceColor', [0.2, 0.6, 0.8], 'FaceAlpha', 0.8);
        set(gca, 'XTick', x, 'XTickLabel', {'均值', '标准差', '最小值', '最大值'});
        legend(elem1, elem2, 'Location', 'best');
        title('统计信息对比');
        grid on;
        xtickangle(45);
        
        % 5. 移动窗口相关性（优化配色）
        subplot(2, 3, 5);
        window_size = 10;
        moving_corrs = zeros(1, size(data, 1) - window_size + 1);
        for i = 1:length(moving_corrs)
            window_data = data(i:i+window_size-1, :);
            moving_corrs(i) = manual_corr(window_data(:, idx1), window_data(:, idx2));
        end
        plot(window_size:size(data, 1), moving_corrs, 'g-', 'LineWidth', 2);
        title(sprintf('移动窗口相关性 (窗口=%d)', window_size));
        xlabel('样品序号');
        ylabel('相关系数');
        grid on;
        ylim([-1.1, 1.1]);
        % 添加阈值线
        % 全局变量已在最外层作用域声明
        global analysis_params;
        plot([window_size, size(data, 1)], [analysis_params.correlation_threshold, analysis_params.correlation_threshold], ...
             'k--', 'LineWidth', 1.5, 'DisplayName', '阈值');
        plot([window_size, size(data, 1)], [-analysis_params.correlation_threshold, -analysis_params.correlation_threshold], ...
             'k--', 'LineWidth', 1.5);
        legend('Location', 'best');
        
        % 6. 分析结论（完全重写，使用更简洁的布局）
        subplot(2, 3, 6);
        axis off;
        
        mean_corr = mean(window_corrs);
        std_corr = std(window_corrs);
        stability_score = 1 - std_corr; % 稳定性得分（1为最稳定）
        
        % 相关性强度和类型判断 - 简化版本
        if abs(mean_corr) > 0.8
            strength = '强';
        elseif abs(mean_corr) > 0.6
            strength = '中';
        elseif abs(mean_corr) > 0.4
            strength = '弱';
        else
            strength = '极弱';
        end
        
        if mean_corr > 0
            type = '正';
        else
            type = '负';
        end
        
        % 稳定性判断 - 简化版本
        if stability_score > 0.8
            stability_desc = '很稳';
        elseif stability_score > 0.6
            stability_desc = '稳定';
        elseif stability_score > 0.4
            stability_desc = '一般';
        else
            stability_desc = '不稳';
        end
        
        % 创建一个简洁的结论列表
        conclusion_list = {'分析结论:'; ''; ...
                          sprintf('平均相关: %.3f', mean_corr); ...
                          sprintf('类型: %s%s相关', strength, type); ...
                          sprintf('稳定性: %.3f (%s)', stability_score, stability_desc); ...
                          sprintf('范围: [%.3f, %.3f]', min(window_corrs), max(window_corrs)); ...
                          ''; ...
                          sprintf('%.0f%%窗口达高相关', ...
                                 round(sum(abs(window_corrs) >= analysis_params.correlation_threshold) / n_windows * 100))};
        
        % 使用单一文本对象显示所有结论，避免多个文本对象重叠
        text(0.1, 0.9, conclusion_list, 'FontSize', 9, 'VerticalAlignment', 'top', 'FontWeight', 'bold');
        
        % 导出按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '导出图表', ...
                 'Position', [850, 20, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.2, 0.6, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @export_pair_plot);
        
        % 定义导出回调函数（匿名函数）
        export_pair_plot = @(~,~)export_pair_plot_callback(fig, elem1, elem2);
    end

    function create_analysis_report()
        % 创建分析报告 - 优化结果展示
        % 全局变量已在最外层作用域声明
        global analysis_results element_names;
        
        fig = figure('Name', '分析报告 (v4.0)', ...
                    'NumberTitle', 'off', ...
                    'Position', [100, 100, 1000, 700]);
        
        n_windows = size(analysis_results.correlation_matrices, 3);
        n_elements = length(element_names);
        
        % 1. 最终相关性矩阵（优化配色）
        subplot(2, 3, 1);
        final_corr = analysis_results.correlation_matrices(:, :, end);
        imagesc(final_corr, [-1, 1]);
        colormap(jet);
        colorbar;
        title('最终相关性矩阵');
        set(gca, 'XTick', 1:n_elements, 'YTick', 1:n_elements, ...
                'XTickLabel', element_names, 'YTickLabel', element_names);
        xtickangle(45);
        % 添加数值标签（只显示高相关系数）
        for i = 1:n_elements
            for j = 1:n_elements
                if abs(final_corr(i,j)) >= analysis_params.correlation_threshold && i ~= j
                    text(j, i, sprintf('%.2f', final_corr(i,j)), ...
                         'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
                         'FontWeight', 'bold', 'Color', 'white', 'FontSize', 8);
                end
            end
        end
        
        % 2. 高相关性对统计（优化配色）
        subplot(2, 3, 2);
        pair_counts = zeros(1, n_windows);
        strong_counts = zeros(1, n_windows);
        medium_counts = zeros(1, n_windows);
        
        for win = 1:n_windows
            if ~isempty(analysis_results.high_corr_pairs{win}) && isfield(analysis_results.high_corr_pairs{win}, 'values')
                corr_values = abs(analysis_results.high_corr_pairs{win}.values);
                pair_counts(win) = numel(corr_values);
                strong_counts(win) = sum(corr_values >= 0.8);
                medium_counts(win) = sum(corr_values >= 0.6 & corr_values < 0.8);
            else
                pair_counts(win) = 0;
                strong_counts(win) = 0;
                medium_counts(win) = 0;
            end
        end
        
        bar(1:n_windows, pair_counts, 'FaceColor', [0.2, 0.6, 0.8]);
        hold on;
        bar(1:n_windows, strong_counts, 'FaceColor', [0.8, 0.2, 0.2], 'FaceAlpha', 0.8, 'DisplayName', '强相关');
        bar(1:n_windows, medium_counts, 'FaceColor', [0.9, 0.6, 0.2], 'FaceAlpha', 0.8, 'DisplayName', '中等相关');
        title('各窗口高相关性对数量分布');
        xlabel('窗口序号');
        ylabel('数量');
        grid on;
        legend('Location', 'best');
        hold off;
        
        % 3. 元素活跃度排名（优化展示）
        subplot(2, 3, 3);
        element_activity = zeros(n_elements, 1);
        for win = 1:n_windows
            if ~isempty(analysis_results.high_corr_pairs{win}) && isfield(analysis_results.high_corr_pairs{win}, 'pairs')
                pairs_data = analysis_results.high_corr_pairs{win};
                for i = 1:numel(pairs_data.pairs)
                    pair = pairs_data.pairs{i};
                    elements = strsplit(pair, '-');
                    idx1 = find(strcmp(element_names, elements{1}));
                    idx2 = find(strcmp(element_names, elements{2}));
                    if ~isempty(idx1), element_activity(idx1) = element_activity(idx1) + 1; end
                    if ~isempty(idx2), element_activity(idx2) = element_activity(idx2) + 1; end
                end
            end
        end
        
        % 排序
        [sorted_activity, sorted_idx] = sort(element_activity, 'descend');
        sorted_names = element_names(sorted_idx);
        
        bar(1:n_elements, sorted_activity, 'FaceColor', [0.3, 0.7, 0.3], 'FaceAlpha', 0.8);
        title('元素相关性活跃度排名');
        xlabel('元素');
        ylabel('参与高相关对次数');
        set(gca, 'XTick', 1:n_elements, 'XTickLabel', sorted_names);
        xtickangle(45);
        grid on;
        % 添加数值标签
        for i = 1:min(5, n_elements) % 只显示前5个
            text(i, sorted_activity(i) + 0.5, sprintf('%d', sorted_activity(i)), ...
                 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
        end
        
        % 4. 相关性强度分布（新增）
        subplot(2, 3, 4);
        all_corrs = [];
        for win = 1:n_windows
            corr_mat = analysis_results.correlation_matrices(:, :, win);
            all_corrs = [all_corrs; corr_mat(triu(true(n_elements), 1))]; % 上三角矩阵，排除对角线
        end
        
        if ~isempty(all_corrs)
            strong_corr = sum(abs(all_corrs) >= 0.8);
            medium_corr = sum(abs(all_corrs) >= 0.6 & abs(all_corrs) < 0.8);
            weak_corr = sum(abs(all_corrs) >= 0.4 & abs(all_corrs) < 0.6);
            no_corr = sum(abs(all_corrs) < 0.4);
            
            pie_data = [strong_corr, medium_corr, weak_corr, no_corr];
            pie_labels = {sprintf('强相关\n(%.1f%%)', strong_corr/sum(pie_data)*100), ...
                         sprintf('中等相关\n(%.1f%%)', medium_corr/sum(pie_data)*100), ...
                         sprintf('弱相关\n(%.1f%%)', weak_corr/sum(pie_data)*100), ...
                         sprintf('无相关\n(%.1f%%)', no_corr/sum(pie_data)*100)};
            pie_colors = [0.8,0.2,0.2; 0.9,0.6,0.2; 0.3,0.7,0.3; 0.8,0.8,0.8];
            
            pie(pie_data, pie_labels);
            colormap(pie_colors);
            title('相关性强度分布');
        else
            text(0.5, 0.5, '无相关数据', 'HorizontalAlignment', 'center', ...
                 'VerticalAlignment', 'middle', 'FontSize', 12);
            axis off;
        end
        
        % 5. 稳定相关对统计（新增）
        subplot(2, 3, 5);
        if n_windows >= 2
            % 统计各相关对出现的窗口数
            pair_occurrence = containers.Map('KeyType', 'char', 'ValueType', 'double');
            for win = 1:n_windows
                if ~isempty(analysis_results.high_corr_pairs{win}) && isfield(analysis_results.high_corr_pairs{win}, 'values') && isfield(analysis_results.high_corr_pairs{win}, 'pairs')
                    all_corr_values = [all_corr_values; analysis_results.high_corr_pairs{win}.values];
                    all_corr_pairs = [all_corr_pairs; analysis_results.high_corr_pairs{win}.pairs];
                end
            end
            
            if ~isempty(all_corr_values)
                [max_corr_val, max_corr_idx] = max(abs(all_corr_values));
                summary_list{end+1} = sprintf('最强: %s (%.3f)', all_corr_pairs{max_corr_idx}, all_corr_values(max_corr_idx));
            end
        end
        
        % 使用单一文本对象显示所有总结信息
        text(0.1, 0.9, summary_list, 'FontSize', 9, 'VerticalAlignment', 'top', 'FontWeight', 'bold');
        
        % 导出按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '导出报告', ...
                 'Position', [850, 20, 120, 35], ...
                 'FontSize', 11, ...
                 'BackgroundColor', [0.2, 0.6, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @export_report);
        
        % 定义导出回调函数（匿名函数）
        export_report = @(~,~)export_report_callback(fig);
    end

    function fig = create_comprehensive_plot(results, element_names)
        % 创建综合图表
        fig = figure('Name', '元素相关性综合分析图', ...
                    'NumberTitle', 'off', ...
                    'Position', [100, 100, 1000, 800]);
        
        n_elements = length(element_names);
        n_windows = size(results.correlation_matrices, 3);
        
        % 1. 平均相关性矩阵
        subplot(2, 2, 1);
        avg_corr = mean(results.correlation_matrices, 3);
        imagesc(avg_corr, [-1, 1]);
        colormap(jet);
        colorbar;
        title('平均相关性矩阵');
        set(gca, 'XTick', 1:n_elements, 'YTick', 1:n_elements, ...
                'XTickLabel', element_names, 'YTickLabel', element_names);
        xtickangle(45);
        
        % 2. 相关性演化趋势
        subplot(2, 2, 2);
        max_corrs = zeros(1, n_windows);
        mean_corrs = zeros(1, n_windows);
        for win = 1:n_windows
            corr_mat = results.correlation_matrices(:, :, win);
            triu_corr = corr_mat(triu(true(n_elements), 1));
            max_corrs(win) = max(abs(triu_corr));
            mean_corrs(win) = mean(abs(triu_corr));
        end
        plot(1:n_windows, max_corrs, 'ro-', 'LineWidth', 2, 'DisplayName', '最大相关');
        hold on;
        plot(1:n_windows, mean_corrs, 'bs-', 'LineWidth', 2, 'DisplayName', '平均相关');
        title('相关性演化趋势');
        xlabel('窗口序号');
        ylabel('相关系数');
        legend('Location', 'best');
        grid on;
        hold off;
        
        % 3. 高相关性对统计
        subplot(2, 2, 3);
        pair_counts = zeros(1, n_windows);
        for win = 1:n_windows
            if ~isempty(results.high_corr_pairs{win}) && isfield(results.high_corr_pairs{win}, 'values')
                pair_counts(win) = numel(results.high_corr_pairs{win}.values);
            else
                pair_counts(win) = 0;
            end
        end
        bar(1:n_windows, pair_counts, 'FaceColor', [0.2, 0.6, 0.8]);
        title('高相关性对数量分布');
        xlabel('窗口序号');
        ylabel('数量');
        grid on;
        
        % 4. 元素活跃度排名
        subplot(2, 2, 4);
        element_activity = zeros(n_elements, 1);
        for win = 1:n_windows
            if ~isempty(results.high_corr_pairs{win}) && isfield(results.high_corr_pairs{win}, 'pairs')
                pairs_data = results.high_corr_pairs{win};
                for i = 1:numel(pairs_data.pairs)
                    pair = pairs_data.pairs{i};
                    elements = strsplit(pair, '-');
                    idx1 = find(strcmp(element_names, elements{1}));
                    idx2 = find(strcmp(element_names, elements{2}));
                    if ~isempty(idx1), element_activity(idx1) = element_activity(idx1) + 1; end
                    if ~isempty(idx2), element_activity(idx2) = element_activity(idx2) + 1; end
                end
            end
        end
        
        [sorted_activity, sorted_idx] = sort(element_activity, 'descend');
        sorted_names = element_names(sorted_idx);
        
        bar(1:n_elements, sorted_activity, 'FaceColor', [0.3, 0.7, 0.3]);
        title('元素相关性活跃度排名');
        xlabel('元素');
        ylabel('参与高相关对次数');
        set(gca, 'XTick', 1:n_elements, 'XTickLabel', sorted_names);
        xtickangle(45);
        grid on;
    end

    % 新增：进一步分析功能
    function advanced_analysis(~, ~)
        % 全局变量已在外部函数声明
        global data element_names period_data mineral_data;
        
        if isempty(data)
            update_status('错误: 请先导入数据');
            msgbox('请先导入数据或生成示例数据', '数据未加载', 'warn');
            return;
        end
        
        fig = figure('Name', '进一步分析', ...
                    'NumberTitle', 'off', ...
                    'MenuBar', 'none', ...
                    'ToolBar', 'none', ...
                    'Position', [200, 200, 800, 600], ...
                    'Color', [0.96, 0.96, 0.96]);
        
        uicontrol('Style', 'text', ...
                 'String', '进一步分析选项', ...
                 'Position', [300, 550, 200, 30], ...
                 'FontSize', 16, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'center');
        
        % 矿物类型分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '📊 矿物类型分析', ...
                 'Position', [100, 480, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.2, 0.6, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @mineral_type_analysis);
        
        % 期次分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '📈 期次对比分析', ...
                 'Position', [500, 480, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.8, 0.6, 0.2], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @period_comparison_analysis);
        
        % 箱线图分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '📦 元素箱线图', ...
                 'Position', [100, 400, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.3, 0.7, 0.3], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @element_boxplot);
        
        % 主成分分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔬 主成分分析', ...
                 'Position', [500, 400, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.6, 0.2, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @principal_component_analysis);
        
        % 聚类分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '🎯 元素聚类分析', ...
                 'Position', [100, 320, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.7, 0.3, 0.3], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @element_clustering);
        
        % 数据质量评估
        uicontrol('Style', 'pushbutton', ...
                 'String', '✅ 数据质量评估', ...
                 'Position', [500, 320, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.5, 0.5, 0.5], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @data_quality_assessment);
        
        % 关闭按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '关闭', ...
                 'Position', [350, 50, 100, 30], ...
                 'Callback', @(~,~) close(fig));
        
        % 矿物类型分析函数
        function mineral_type_analysis(~, ~)
            if isempty(mineral_data) || length(mineral_data) ~= size(data, 1)
                msgbox('矿物类型数据缺失或不完整', '数据缺失', 'warn');
                return;
            end
            
            unique_minerals = unique(mineral_data);
            if length(unique_minerals) < 2
                msgbox('矿物类型数量不足，无法进行分析', '数据不足', 'warn');
                return;
            end
            
            fig = figure('Name', '矿物类型分析', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 矿物类型元素浓度对比
            subplot(2, 2, 1);
            selected_elements = element_names(1:min(4, length(element_names)));
            selected_indices = zeros(1, length(selected_elements));
            for i = 1:length(selected_elements)
                selected_indices(i) = find(strcmp(element_names, selected_elements{i}));
            end
            
            box_data = cell(length(unique_minerals), length(selected_elements));
            for i = 1:length(unique_minerals)
                mineral_idx = strcmp(mineral_data, unique_minerals{i});
                for j = 1:length(selected_elements)
                    box_data{i, j} = data(mineral_idx, selected_indices(j));
                end
            end
            
            boxplot(box_data, 'Labels', selected_elements);
            title('矿物类型元素浓度对比');
            xlabel('元素');
            ylabel('浓度');
            grid on;
            
            % 矿物类型统计
            subplot(2, 2, 2);
            mineral_counts = zeros(1, length(unique_minerals));
            for i = 1:length(unique_minerals)
                mineral_counts(i) = sum(strcmp(mineral_data, unique_minerals{i}));
            end
            
            pie(mineral_counts, unique_minerals);
            title('矿物类型分布');
            
            % 矿物类型相关性热图
            subplot(2, 2, 3);
            mineral_corr = zeros(length(unique_minerals));
            for i = 1:length(unique_minerals)
                for j = i:length(unique_minerals)
                    mineral_i_data = data(strcmp(mineral_data, unique_minerals{i}), :);
                    mineral_j_data = data(strcmp(mineral_data, unique_minerals{j}), :);
                    
                    if size(mineral_i_data, 1) > 0 && size(mineral_j_data, 1) > 0
                        % 计算平均相关性
                        avg_corr = 0;
                        n_corr = 0;
                        for k = 1:size(mineral_i_data, 2)
                            for l = 1:size(mineral_j_data, 2)
                                if k ~= l
                                    corr_val = manual_corr(mineral_i_data(:, k), mineral_j_data(:, l));
                                    avg_corr = avg_corr + corr_val;
                                    n_corr = n_corr + 1;
                                end
                            end
                        end
                        if n_corr > 0
                            mineral_corr(i, j) = avg_corr / n_corr;
                            mineral_corr(j, i) = mineral_corr(i, j);
                        end
                    end
                end
            end
            
            imagesc(mineral_corr, [-1, 1]);
            colorbar;
            title('矿物类型相关性热图');
            set(gca, 'XTick', 1:length(unique_minerals), 'YTick', 1:length(unique_minerals), ...
                    'XTickLabel', unique_minerals, 'YTickLabel', unique_minerals);
            xtickangle(45);
            
            % 矿物类型统计信息
            subplot(2, 2, 4);
            axis off;
            
            stats_text = {'矿物类型分析统计:'; ''};
            for i = 1:length(unique_minerals)
                stats_text{end+1} = sprintf('%s: %d个样品', unique_minerals{i}, mineral_counts(i));
            end
            
            text(0.1, 0.9, stats_text, 'FontSize', 10, 'VerticalAlignment', 'top');
        end
        
        % 期次对比分析函数
        function period_comparison_analysis(~, ~)
            if isempty(period_data) || length(period_data) ~= size(data, 1)
                msgbox('期次数据缺失或不完整', '数据缺失', 'warn');
                return;
            end
            
            unique_periods = unique(period_data);
            if length(unique_periods) < 2
                msgbox('期次数量不足，无法进行对比分析', '数据不足', 'warn');
                return;
            end
            
            fig = figure('Name', '期次对比分析', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 期次元素浓度对比
            subplot(2, 2, 1);
            selected_elements = element_names(1:min(4, length(element_names)));
            selected_indices = zeros(1, length(selected_elements));
            for i = 1:length(selected_elements)
                selected_indices(i) = find(strcmp(element_names, selected_elements{i}));
            end
            
            box_data = cell(length(unique_periods), length(selected_elements));
            for i = 1:length(unique_periods)
                period_idx = period_data == unique_periods(i);
                for j = 1:length(selected_elements)
                    box_data{i, j} = data(period_idx, selected_indices(j));
                end
            end
            
            boxplot(box_data, 'Labels', selected_elements);
            title('期次元素浓度对比');
            xlabel('元素');
            ylabel('浓度');
            grid on;
            
            % 期次统计
            subplot(2, 2, 2);
            period_counts = zeros(1, length(unique_periods));
            for i = 1:length(unique_periods)
                period_counts(i) = sum(period_data == unique_periods(i));
            end
            
            bar(1:length(unique_periods), period_counts, 'FaceColor', [0.2, 0.6, 0.8]);
            title('期次样品数量分布');
            xlabel('期次');
            ylabel('样品数量');
            set(gca, 'XTick', 1:length(unique_periods), 'XTickLabel', unique_periods);
            grid on;
            
            % 期次相关性演化
            subplot(2, 2, 3);
            if length(selected_elements) >= 2
                for i = 1:length(unique_periods)
                    period_idx = period_data == unique_periods(i);
                    if sum(period_idx) >= 2
                        period_data_subset = data(period_idx, selected_indices(1:2));
                        corr_val = manual_corr(period_data_subset(:, 1), period_data_subset(:, 2));
                        plot(i, corr_val, 'o-', 'MarkerSize', 10, 'MarkerFaceColor', [0.2, 0.6, 0.8]);
                        hold on;
                    end
                end
                title(sprintf('%s-%s 期次相关性演化', selected_elements{1}, selected_elements{2}));
                xlabel('期次');
                ylabel('相关系数');
                set(gca, 'XTick', 1:length(unique_periods), 'XTickLabel', unique_periods);
                grid on;
                ylim([-1.1, 1.1]);
                hold off;
            else
                text(0.5, 0.5, '元素数量不足', 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'middle', 'FontSize', 12);
                axis off;
            end
            
            % 期次统计信息
            subplot(2, 2, 4);
            axis off;
            
            stats_text = {'期次分析统计:'; ''};
            for i = 1:length(unique_periods)
                period_idx = period_data == unique_periods(i);
                period_data_subset = data(period_idx, :);
                avg_concentration = mean(period_data_subset(:));
                stats_text{end+1} = sprintf('期次%d: %d个样品, 平均浓度%.2f', ...
                                          unique_periods(i), sum(period_idx), avg_concentration);
            end
            
            text(0.1, 0.9, stats_text, 'FontSize', 10, 'VerticalAlignment', 'top');
        end
        
        % 元素箱线图函数
        function element_boxplot(~, ~)
            fig = figure('Name', '元素箱线图分析', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 选择要显示的元素（最多10个）
            n_display = min(10, length(element_names));
            display_data = data(:, 1:n_display);
            
            % 创建箱线图
            boxplot(display_data, 'Labels', element_names(1:n_display));
            title('元素浓度分布箱线图');
            xlabel('元素');
            ylabel('浓度');
            grid on;
            xtickangle(45);
            
            % 添加统计信息
            stats_text = {'箱线图说明:'; ''; ...
                         '• 箱体: 25%-75%分位数'; ...
                         '• 中位数: 箱体中的线'; ...
                         '• 须: 最小值到最大值'; ...
                         '• 离群值: 单独的点'};
            
            text(0.02, 0.02, stats_text, 'Units', 'normalized', 'FontSize', 10, 'VerticalAlignment', 'bottom');
        end
        
        % 主成分分析函数（简化版）
        function principal_component_analysis(~, ~)
            % 简化版主成分分析，不依赖统计工具箱
            fig = figure('Name', '主成分分析（简化版）', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 数据标准化
            [n_samples, n_elements] = size(data);
            if n_elements < 3
                msgbox('元素数量不足，无法进行主成分分析', '数据不足', 'warn');
                return;
            end
            
            % 标准化数据
            data_std = zeros(size(data));
            for i = 1:n_elements
                data_std(:, i) = (data(:, i) - mean(data(:, i))) / std(data(:, i));
            end
            
            % 计算协方差矩阵
            cov_matrix = (data_std' * data_std) / (n_samples - 1);
            
            % 使用eig函数计算特征值和特征向量（MATLAB内置函数）
            [eigenvectors, eigenvalues] = eig(cov_matrix);
            
            % 对特征值排序
            [eigenvalues, idx] = sort(diag(eigenvalues), 'descend');
            eigenvectors = eigenvectors(:, idx);
            
            % 计算主成分得分
            pc_scores = data_std * eigenvectors;
            
            % 贡献率
            explained_variance = eigenvalues / sum(eigenvalues) * 100;
            
            % 绘制结果
            % 1. 贡献率图
            subplot(2, 2, 1);
            bar(1:length(eigenvalues), explained_variance);
            title('主成分贡献率');
            xlabel('主成分');
            ylabel('贡献率 (%)');
            grid on;
            
            % 2. 累计贡献率
            subplot(2, 2, 2);
            plot(1:length(eigenvalues), cumsum(explained_variance), 'o-', 'LineWidth', 2);
            title('累计贡献率');
            xlabel('主成分');
            ylabel('累计贡献率 (%)');
            grid on;
            
            % 3. 主成分载荷图
            subplot(2, 2, 3);
            bar(1:n_elements, eigenvectors(:, 1), 'FaceColor', [0.2, 0.6, 0.8]);
            hold on;
            bar(1:n_elements, eigenvectors(:, 2), 'FaceColor', [0.8, 0.2, 0.2]);
            title('主成分载荷');
            xlabel('元素');
            ylabel('载荷系数');
            set(gca, 'XTick', 1:n_elements, 'XTickLabel', element_names);
            xtickangle(45);
            legend('PC1', 'PC2', 'Location', 'best');
            grid on;
            hold off;
            
            % 4. 主成分得分散点图
            subplot(2, 2, 4);
            scatter(pc_scores(:, 1), pc_scores(:, 2), 50, [0.2, 0.6, 0.8], 'filled');
            title(sprintf('主成分得分散点图 (PC1:%.1f%%, PC2:%.1f%%)', ...
                        explained_variance(1), explained_variance(2)));
            xlabel('PC1');
            ylabel('PC2');
            grid on;
            
            % 添加分析说明
            analysis_text = {'主成分分析说明:'; ''; ...
                           sprintf('• 总方差解释: %.1f%%', sum(explained_variance(1:2))); ...
                           sprintf('• PC1主要贡献元素: %s', get_top_contributors(eigenvectors(:, 1), element_names, 3)); ...
                           sprintf('• PC2主要贡献元素: %s', get_top_contributors(eigenvectors(:, 2), element_names, 3))};
            
            text(0.02, 0.02, analysis_text, 'Units', 'normalized', 'FontSize', 10, 'VerticalAlignment', 'bottom');
        end
        
        % 获取主要贡献元素的辅助函数
        function contributors = get_top_contributors(loadings, names, n)
            [~, idx] = sort(abs(loadings), 'descend');
            contributors = '';
            for i = 1:min(n, length(names))
                if i > 1
                    contributors = [contributors, ', '];
                end
                contributors = [contributors, names{idx(i)}];
            end
        end
        
        % 元素聚类分析函数（简化版）
        function element_clustering(~, ~)
            % 简化版聚类分析，使用相关系数作为距离
            fig = figure('Name', '元素聚类分析（简化版）', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 计算元素间的相关系数矩阵
            [n_samples, n_elements] = size(data);
            corr_matrix = zeros(n_elements);
            for i = 1:n_elements
                for j = i:n_elements
                    if i == j
                        corr_matrix(i, j) = 1.0;
                    else
                        r = manual_corr(data(:, i), data(:, j));
                        corr_matrix(i, j) = r;
                        corr_matrix(j, i) = r;
                    end
                end
            end
            
            % 使用相关系数的相反数作为距离
            distance_matrix = 1 - corr_matrix;
            
            % 使用简化的层次聚类（不依赖统计工具箱）
            % 这里使用简单的最近邻聚类
            clusters = cell(n_elements, 1);
            for i = 1:n_elements
                clusters{i} = i;
            end
            
            % 执行聚类
            for k = 1:n_elements-1
                % 找到最相似的两个聚类
                min_dist = inf;
                merge_i = 1;
                merge_j = 2;
                
                for i = 1:length(clusters)
                    for j = i+1:length(clusters)
                        % 计算两个聚类之间的平均距离
                        dist = 0;
                        count = 0;
                        for a = clusters{i}
                            for b = clusters{j}
                                dist = dist + distance_matrix(a, b);
                                count = count + 1;
                            end
                        end
                        avg_dist = dist / count;
                        
                        if avg_dist < min_dist
                            min_dist = avg_dist;
                            merge_i = i;
                            merge_j = j;
                        end
                    end
                end
                
                % 合并聚类
                clusters{merge_i} = [clusters{merge_i}, clusters{merge_j}];
                clusters(merge_j) = [];
            end
            
            % 绘制聚类结果（简化的树状图）
            subplot(2, 1, 1);
            % 这里只是一个示意，实际的树状图需要更复杂的计算
            dendro_data = zeros(n_elements, 2);
            for i = 1:n_elements
                dendro_data(i, 1) = i;
                dendro_data(i, 2) = 0;
            end
            
            plot(dendro_data(:, 1), dendro_data(:, 2), 'o-', 'LineWidth', 2);
            title('元素聚类分析（简化版）');
            xlabel('元素');
            ylabel('距离');
            set(gca, 'XTick', 1:n_elements, 'XTickLabel', element_names);
            xtickangle(45);
            grid on;
            
            % 聚类结果说明
            subplot(2, 1, 2);
            axis off;
            
            cluster_text = {'聚类分析结果:'; ''};
            for i = 1:length(clusters)
                cluster_elements = element_names(clusters{i});
                cluster_text{end+1} = sprintf('聚类%d: %s', i, strjoin(cluster_elements, ', '));
            end
            
            text(0.1, 0.9, cluster_text, 'FontSize', 10, 'VerticalAlignment', 'top');
        end
        
        % 数据质量评估函数
        function data_quality_assessment(~, ~)
            fig = figure('Name', '数据质量评估', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            [n_samples, n_elements] = size(data);
            
            % 1. 数据分布直方图
            subplot(2, 2, 1);
            hist_data = data(:, 1:min(4, n_elements));
            hist(hist_data, 20);
            title('元素浓度分布直方图');
            xlabel('浓度');
            ylabel('频率');
            legend(element_names(1:min(4, n_elements)), 'Location', 'best');
            grid on;
            
            % 2. 数据质量指标
            subplot(2, 2, 2);
            axis off;
            
            % 计算数据质量指标
            data_range = max(data(:)) - min(data(:));
            data_mean = mean(data(:));
            data_std = std(data(:));
            data_skewness = skewness(data(:)); % 偏度
            data_kurtosis = kurtosis(data(:)); % 峰度
            
            quality_text = {'数据质量评估:'; ''; ...
                          sprintf('• 数据范围: %.2f - %.2f', min(data(:)), max(data(:))); ...
                          sprintf('• 平均值: %.2f', data_mean); ...
                          sprintf('• 标准差: %.2f', data_std); ...
                          sprintf('• 偏度: %.3f (0为对称分布)', data_skewness); ...
                          sprintf('• 峰度: %.3f (3为正态分布)', data_kurtosis)};
            
            text(0.1, 0.9, quality_text, 'FontSize', 10, 'VerticalAlignment', 'top');
            
            % 3. 元素相关性热力图
            subplot(2, 2, 3);
            if n_elements > 1
                corr_matrix = zeros(n_elements);
                for i = 1:n_elements
                    for j = i:n_elements
                        if i == j
                            corr_matrix(i, j) = 1.0;
                        else
                            r = manual_corr(data(:, i), data(:, j));
                            corr_matrix(i, j) = r;
                            corr_matrix(j, i) = r;
                        end
                    end
                end
                
                imagesc(corr_matrix, [-1, 1]);
                colorbar;
                title('元素相关性热力图');
                set(gca, 'XTick', 1:n_elements, 'YTick', 1:n_elements, ...
                        'XTickLabel', element_names, 'YTickLabel', element_names);
                xtickangle(45);
            else
                text(0.5, 0.5, '元素数量不足', 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'middle', 'FontSize', 12);
                axis off;
            end
            
            % 4. 数据质量评分
            subplot(2, 2, 4);
            axis off;
            
            % 计算数据质量评分（0-100分）
            % 基于数据的变异性、分布特征等
            variability_score = min(100, max(0, (data_std / data_mean) * 100));
            distribution_score = min(100, max(0, 100 - abs(data_skewness) * 20 - abs(data_kurtosis - 3) * 10));
            completeness_score = 100; % 假设数据完整
            overall_score = (variability_score + distribution_score + completeness_score) / 3;
            
            quality_rating = '';
            if overall_score >= 90
                quality_rating = '优秀';
            elseif overall_score >= 80
                quality_rating = '良好';
            elseif overall_score >= 70
                quality_rating = '中等';
            elseif overall_score >= 60
                quality_rating = '一般';
            else
                quality_rating = '较差';
            end
            
            rating_text = {'数据质量评分:'; ''; ...
                         sprintf('• 变异性评分: %.1f', variability_score); ...
                         sprintf('• 分布评分: %.1f', distribution_score); ...
                         sprintf('• 完整性评分: %.1f', completeness_score); ...
                         ''; ...
                         sprintf('总体评分: %.1f (%s)', overall_score, quality_rating)};
            
            text(0.1, 0.9, rating_text, 'FontSize', 10, 'VerticalAlignment', 'top');
        end
        
        % 简化版偏度计算
        function s = skewness(x)
            x = x(:);
            n = length(x);
            m = mean(x);
            s = sum((x - m).^3) / (n * std(x)^3);
        end
        
        % 简化版峰度计算
        function k = kurtosis(x)
            x = x(:);
            n = length(x);
            m = mean(x);
            k = sum((x - m).^4) / (n * std(x)^4);
        end
    end
    
    % 导出图表回调函数
    function export_plot_callback(fig, target_elem)
        [filename, pathname] = uiputfile({'*.png'; '*.jpg'; '*.pdf'; '*.fig'}, ...
                                       sprintf('保存%s相关分析图表', target_elem));
        if isequal(filename, 0)
            return;
        end
        
        fullpath = fullfile(pathname, filename);
        [~, ~, ext] = fileparts(filename);
        
        try
            switch lower(ext)
                case '.png'
                    print(fig, fullpath, '-dpng', '-r300');
                case '.jpg'
                    print(fig, fullpath, '-djpeg', '-r300');
                case '.pdf'
                    print(fig, fullpath, '-dpdf', '-r300');
                case '.fig'
                    saveas(fig, fullpath, 'fig');
                otherwise
                    error('不支持的文件格式');
            end
            
            msgbox(sprintf('图表已保存至:\n%s', fullpath), '导出成功', 'help');
        catch ME
            msgbox(sprintf('导出失败:\n%s', ME.message), '导出错误', 'error');
        end
    end
end

% ===== 数据标准化函数 =====

function normalized_data = normalize_data_by_element(data, method)
    % 按元素消除量纲（数据标准化）
    % 输入:
    %   data - 原始数据矩阵 (样品数 x 元素数)
    %   method - 标准化方法: 'zscore' (默认), 'minmax', 'robust'
    % 输出:
    %   normalized_data - 标准化后的数据矩阵
    
    if nargin < 2
        method = 'zscore';
    end
    
    normalized_data = zeros(size(data));
    
    for i = 1:size(data, 2)
        element_data = data(:, i);
        
        switch lower(method)
            case 'zscore'
                % Z-score 标准化: (x - μ) / σ
                mu = mean(element_data);
                sigma = std(element_data);
                if sigma > 0
                    normalized_data(:, i) = (element_data - mu) / sigma;
                else
                    normalized_data(:, i) = zeros(size(element_data));
                end
                
            case 'minmax'
                % 最小-最大标准化: (x - min) / (max - min)
                min_val = min(element_data);
                max_val = max(element_data);
                range_val = max_val - min_val;
                if range_val > 0
                    normalized_data(:, i) = (element_data - min_val) / range_val;
                else
                    normalized_data(:, i) = zeros(size(element_data));
                end
                
            case 'robust'
                % 稳健标准化: (x - median) / IQR
                med = median(element_data);
                iqr_val = iqr(element_data);
                if iqr_val > 0
                    normalized_data(:, i) = (element_data - med) / iqr_val;
                else
                    normalized_data(:, i) = zeros(size(element_data));
                end
                
            otherwise
                error('不支持的标准化方法');
        end
    end
end

function [normalized_data, normalization_params] = normalize_data_by_element_with_params(data, method)
    % 按元素消除量纲并保存标准化参数
    % 输入:
    %   data - 原始数据矩阵 (样品数 x 元素数)
    %   method - 标准化方法: 'zscore' (默认), 'minmax', 'robust'
    % 输出:
    %   normalized_data - 标准化后的数据矩阵
    %   normalization_params - 标准化参数结构
    
    if nargin < 2
        method = 'zscore';
    end
    
    normalized_data = zeros(size(data));
    normalization_params = struct('method', method, ...
                                  'params', cell(1, size(data, 2)));
    
    for i = 1:size(data, 2)
        element_data = data(:, i);
        
        switch lower(method)
            case 'zscore'
                % Z-score 标准化
                mu = mean(element_data);
                sigma = std(element_data);
                if sigma > 0
                    normalized_data(:, i) = (element_data - mu) / sigma;
                    normalization_params.params{i} = struct('mu', mu, 'sigma', sigma);
                else
                    normalized_data(:, i) = zeros(size(element_data));
                    normalization_params.params{i} = struct('mu', mu, 'sigma', 1);
                end
                
            case 'minmax'
                % 最小-最大标准化
                min_val = min(element_data);
                max_val = max(element_data);
                range_val = max_val - min_val;
                if range_val > 0
                    normalized_data(:, i) = (element_data - min_val) / range_val;
                    normalization_params.params{i} = struct('min', min_val, 'max', max_val);
                else
                    normalized_data(:, i) = zeros(size(element_data));
                    normalization_params.params{i} = struct('min', min_val, 'max', min_val + 1);
                end
                
            case 'robust'
                % 稳健标准化
                med = median(element_data);
                iqr_val = iqr(element_data);
                if iqr_val > 0
                    normalized_data(:, i) = (element_data - med) / iqr_val;
                    normalization_params.params{i} = struct('median', med, 'iqr', iqr_val);
                else
                    normalized_data(:, i) = zeros(size(element_data));
                    normalization_params.params{i} = struct('median', med, 'iqr', 1);
                end
        end
    end
end

function denormalized_data = denormalize_data_by_element(normalized_data, normalization_params)
    % 使用保存的参数对数据进行反标准化
    % 输入:
    %   normalized_data - 标准化后的数据矩阵
    %   normalization_params - 标准化参数结构
    % 输出:
    %   denormalized_data - 反标准化后的数据矩阵
    
    denormalized_data = zeros(size(normalized_data));
    method = normalization_params.method;
    
    for i = 1:size(normalized_data, 2)
        element_data = normalized_data(:, i);
        params = normalization_params.params{i};
        
        switch lower(method)
            case 'zscore'
                % Z-score 反标准化
                denormalized_data(:, i) = element_data * params.sigma + params.mu;
                
            case 'minmax'
                % 最小-最大反标准化
                range_val = params.max - params.min;
                denormalized_data(:, i) = element_data * range_val + params.min;
                
            case 'robust'
                % 稳健反标准化
                denormalized_data(:, i) = element_data * params.iqr + params.median;
        end
    end
end

function [data, normalization_params] = load_and_normalize_data(fullpath, normalize_method)
    % 加载数据并进行标准化
    % 输入:
    %   fullpath - 文件路径
    %   normalize_method - 标准化方法 ('zscore', 'minmax', 'robust')
    % 输出:
    %   data - 标准化后的数据
    %   normalization_params - 标准化参数
    
    % 首先加载原始数据
    [raw_data, element_names, period_data, mineral_data] = load_data_file(fullpath);
    
    % 检查是否需要标准化
    if nargin > 1 && ~isempty(normalize_method)
        % 进行标准化并保存参数
        [data, normalization_params] = normalize_data_by_element_with_params(raw_data, normalize_method);
    else
        % 不进行标准化
        data = raw_data;
        normalization_params = struct('method', 'none', 'params', {});
    end
    
    % 返回所有数据
    assignin('caller', 'element_names', element_names);
    assignin('caller', 'period_data', period_data);
    assignin('caller', 'mineral_data', mineral_data);
end

    function fig = create_comprehensive_plot(results, element_names)
        % 创建综合图表
        fig = figure('Name', '元素相关性综合分析图', ...
                    'NumberTitle', 'off', ...
                    'Position', [100, 100, 1000, 800]);
        
        n_elements = length(element_names);
        n_windows = size(results.correlation_matrices, 3);
        
        % 1. 平均相关性矩阵
        subplot(2, 2, 1);
        avg_corr = mean(results.correlation_matrices, 3);
        imagesc(avg_corr, [-1, 1]);
        colormap(jet);
        colorbar;
        title('平均相关性矩阵');
        set(gca, 'XTick', 1:n_elements, 'YTick', 1:n_elements, ...
                'XTickLabel', element_names, 'YTickLabel', element_names);
        xtickangle(45);
        
        % 2. 相关性演化趋势
        subplot(2, 2, 2);
        max_corrs = zeros(1, n_windows);
        mean_corrs = zeros(1, n_windows);
        for win = 1:n_windows
            corr_mat = results.correlation_matrices(:, :, win);
            triu_corr = corr_mat(triu(true(n_elements), 1));
            max_corrs(win) = max(abs(triu_corr));
            mean_corrs(win) = mean(abs(triu_corr));
        end
        plot(1:n_windows, max_corrs, 'ro-', 'LineWidth', 2, 'DisplayName', '最大相关');
        hold on;
        plot(1:n_windows, mean_corrs, 'bs-', 'LineWidth', 2, 'DisplayName', '平均相关');
        title('相关性演化趋势');
        xlabel('窗口序号');
        ylabel('相关系数');
        legend('Location', 'best');
        grid on;
        hold off;
        
        % 3. 高相关性对统计
        subplot(2, 2, 3);
        pair_counts = zeros(1, n_windows);
        for win = 1:n_windows
            if ~isempty(results.high_corr_pairs{win}) && isfield(results.high_corr_pairs{win}, 'values')
                pair_counts(win) = numel(results.high_corr_pairs{win}.values);
            else
                pair_counts(win) = 0;
            end
        end
        bar(1:n_windows, pair_counts, 'FaceColor', [0.2, 0.6, 0.8]);
        title('高相关性对数量分布');
        xlabel('窗口序号');
        ylabel('数量');
        grid on;
        
        % 4. 元素活跃度排名
        subplot(2, 2, 4);
        element_activity = zeros(n_elements, 1);
        for win = 1:n_windows
            if ~isempty(results.high_corr_pairs{win}) && isfield(results.high_corr_pairs{win}, 'pairs')
                pairs_data = results.high_corr_pairs{win};
                for i = 1:numel(pairs_data.pairs)
                    pair = pairs_data.pairs{i};
                    elements = strsplit(pair, '-');
                    idx1 = find(strcmp(element_names, elements{1}));
                    idx2 = find(strcmp(element_names, elements{2}));
                    if ~isempty(idx1), element_activity(idx1) = element_activity(idx1) + 1; end
                    if ~isempty(idx2), element_activity(idx2) = element_activity(idx2) + 1; end
                end
            end
        end
        
        [sorted_activity, sorted_idx] = sort(element_activity, 'descend');
        sorted_names = element_names(sorted_idx);
        
        bar(1:n_elements, sorted_activity, 'FaceColor', [0.3, 0.7, 0.3]);
        title('元素相关性活跃度排名');
        xlabel('元素');
        ylabel('参与高相关对次数');
        set(gca, 'XTick', 1:n_elements, 'XTickLabel', sorted_names);
        xtickangle(45);
        grid on;
    end

    % 新增：进一步分析功能
    function advanced_analysis(~, ~)
        % 全局变量已在外部函数声明
        global data element_names period_data mineral_data;
        
        if isempty(data)
            update_status('错误: 请先导入数据');
            msgbox('请先导入数据或生成示例数据', '数据未加载', 'warn');
            return;
        end
        
        fig = figure('Name', '进一步分析', ...
                    'NumberTitle', 'off', ...
                    'MenuBar', 'none', ...
                    'ToolBar', 'none', ...
                    'Position', [200, 200, 800, 600], ...
                    'Color', [0.96, 0.96, 0.96]);
        
        uicontrol('Style', 'text', ...
                 'String', '进一步分析选项', ...
                 'Position', [300, 550, 200, 30], ...
                 'FontSize', 16, ...
                 'FontWeight', 'bold', ...
                 'BackgroundColor', [0.96, 0.96, 0.96], ...
                 'HorizontalAlignment', 'center');
        
        % 矿物类型分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '📊 矿物类型分析', ...
                 'Position', [100, 480, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.2, 0.6, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @mineral_type_analysis);
        
        % 期次分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '📈 期次对比分析', ...
                 'Position', [500, 480, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.8, 0.6, 0.2], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @period_comparison_analysis);
        
        % 箱线图分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '📦 元素箱线图', ...
                 'Position', [100, 400, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.3, 0.7, 0.3], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @element_boxplot);
        
        % 主成分分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '🔬 主成分分析', ...
                 'Position', [500, 400, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.6, 0.2, 0.8], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @principal_component_analysis);
        
        % 聚类分析
        uicontrol('Style', 'pushbutton', ...
                 'String', '🎯 元素聚类分析', ...
                 'Position', [100, 320, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.7, 0.3, 0.3], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @element_clustering);
        
        % 数据质量评估
        uicontrol('Style', 'pushbutton', ...
                 'String', '✅ 数据质量评估', ...
                 'Position', [500, 320, 200, 40], ...
                 'FontSize', 12, ...
                 'BackgroundColor', [0.5, 0.5, 0.5], ...
                 'ForegroundColor', 'white', ...
                 'Callback', @data_quality_assessment);
        
        % 关闭按钮
        uicontrol('Style', 'pushbutton', ...
                 'String', '关闭', ...
                 'Position', [350, 50, 100, 30], ...
                 'Callback', @(~,~) close(fig));
        
        % 矿物类型分析函数
        function mineral_type_analysis(~, ~)
            if isempty(mineral_data) || length(mineral_data) ~= size(data, 1)
                msgbox('矿物类型数据缺失或不完整', '数据缺失', 'warn');
                return;
            end
            
            unique_minerals = unique(mineral_data);
            if length(unique_minerals) < 2
                msgbox('矿物类型数量不足，无法进行分析', '数据不足', 'warn');
                return;
            end
            
            fig = figure('Name', '矿物类型分析', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 矿物类型元素浓度对比
            subplot(2, 2, 1);
            selected_elements = element_names(1:min(4, length(element_names)));
            selected_indices = zeros(1, length(selected_elements));
            for i = 1:length(selected_elements)
                selected_indices(i) = find(strcmp(element_names, selected_elements{i}));
            end
            
            box_data = cell(length(unique_minerals), length(selected_elements));
            for i = 1:length(unique_minerals)
                mineral_idx = strcmp(mineral_data, unique_minerals{i});
                for j = 1:length(selected_elements)
                    box_data{i, j} = data(mineral_idx, selected_indices(j));
                end
            end
            
            boxplot(box_data, 'Labels', selected_elements);
            title('矿物类型元素浓度对比');
            xlabel('元素');
            ylabel('浓度');
            grid on;
            
            % 矿物类型统计
            subplot(2, 2, 2);
            mineral_counts = zeros(1, length(unique_minerals));
            for i = 1:length(unique_minerals)
                mineral_counts(i) = sum(strcmp(mineral_data, unique_minerals{i}));
            end
            
            pie(mineral_counts, unique_minerals);
            title('矿物类型分布');
            
            % 矿物类型相关性热图
            subplot(2, 2, 3);
            mineral_corr = zeros(length(unique_minerals));
            for i = 1:length(unique_minerals)
                for j = i:length(unique_minerals)
                    mineral_i_data = data(strcmp(mineral_data, unique_minerals{i}), :);
                    mineral_j_data = data(strcmp(mineral_data, unique_minerals{j}), :);
                    
                    if size(mineral_i_data, 1) > 0 && size(mineral_j_data, 1) > 0
                        % 计算平均相关性
                        avg_corr = 0;
                        n_corr = 0;
                        for k = 1:size(mineral_i_data, 2)
                            for l = 1:size(mineral_j_data, 2)
                                if k ~= l
                                    corr_val = manual_corr(mineral_i_data(:, k), mineral_j_data(:, l));
                                    avg_corr = avg_corr + corr_val;
                                    n_corr = n_corr + 1;
                                end
                            end
                        end
                        if n_corr > 0
                            mineral_corr(i, j) = avg_corr / n_corr;
                            mineral_corr(j, i) = mineral_corr(i, j);
                        end
                    end
                end
            end
            
            imagesc(mineral_corr, [-1, 1]);
            colorbar;
            title('矿物类型相关性热图');
            set(gca, 'XTick', 1:length(unique_minerals), 'YTick', 1:length(unique_minerals), ...
                    'XTickLabel', unique_minerals, 'YTickLabel', unique_minerals);
            xtickangle(45);
            
            % 矿物类型统计信息
            subplot(2, 2, 4);
            axis off;
            
            stats_text = {'矿物类型分析统计:'; ''};
            for i = 1:length(unique_minerals)
                stats_text{end+1} = sprintf('%s: %d个样品', unique_minerals{i}, mineral_counts(i));
            end
            
            text(0.1, 0.9, stats_text, 'FontSize', 10, 'VerticalAlignment', 'top');
        end
        
        % 期次对比分析函数
        function period_comparison_analysis(~, ~)
            if isempty(period_data) || length(period_data) ~= size(data, 1)
                msgbox('期次数据缺失或不完整', '数据缺失', 'warn');
                return;
            end
            
            unique_periods = unique(period_data);
            if length(unique_periods) < 2
                msgbox('期次数量不足，无法进行对比分析', '数据不足', 'warn');
                return;
            end
            
            fig = figure('Name', '期次对比分析', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 期次元素浓度对比
            subplot(2, 2, 1);
            selected_elements = element_names(1:min(4, length(element_names)));
            selected_indices = zeros(1, length(selected_elements));
            for i = 1:length(selected_elements)
                selected_indices(i) = find(strcmp(element_names, selected_elements{i}));
            end
            
            box_data = cell(length(unique_periods), length(selected_elements));
            for i = 1:length(unique_periods)
                period_idx = period_data == unique_periods(i);
                for j = 1:length(selected_elements)
                    box_data{i, j} = data(period_idx, selected_indices(j));
                end
            end
            
            boxplot(box_data, 'Labels', selected_elements);
            title('期次元素浓度对比');
            xlabel('元素');
            ylabel('浓度');
            grid on;
            
            % 期次统计
            subplot(2, 2, 2);
            period_counts = zeros(1, length(unique_periods));
            for i = 1:length(unique_periods)
                period_counts(i) = sum(period_data == unique_periods(i));
            end
            
            bar(1:length(unique_periods), period_counts, 'FaceColor', [0.2, 0.6, 0.8]);
            title('期次样品数量分布');
            xlabel('期次');
            ylabel('样品数量');
            set(gca, 'XTick', 1:length(unique_periods), 'XTickLabel', unique_periods);
            grid on;
            
            % 期次相关性演化
            subplot(2, 2, 3);
            if length(selected_elements) >= 2
                for i = 1:length(unique_periods)
                    period_idx = period_data == unique_periods(i);
                    if sum(period_idx) >= 2
                        period_data_subset = data(period_idx, selected_indices(1:2));
                        corr_val = manual_corr(period_data_subset(:, 1), period_data_subset(:, 2));
                        plot(i, corr_val, 'o-', 'MarkerSize', 10, 'MarkerFaceColor', [0.2, 0.6, 0.8]);
                        hold on;
                    end
                end
                title(sprintf('%s-%s 期次相关性演化', selected_elements{1}, selected_elements{2}));
                xlabel('期次');
                ylabel('相关系数');
                set(gca, 'XTick', 1:length(unique_periods), 'XTickLabel', unique_periods);
                grid on;
                ylim([-1.1, 1.1]);
                hold off;
            else
                text(0.5, 0.5, '元素数量不足', 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'middle', 'FontSize', 12);
                axis off;
            end
            
            % 期次统计信息
            subplot(2, 2, 4);
            axis off;
            
            stats_text = {'期次分析统计:'; ''};
            for i = 1:length(unique_periods)
                period_idx = period_data == unique_periods(i);
                period_data_subset = data(period_idx, :);
                avg_concentration = mean(period_data_subset(:));
                stats_text{end+1} = sprintf('期次%d: %d个样品, 平均浓度%.2f', ...
                                          unique_periods(i), sum(period_idx), avg_concentration);
            end
            
            text(0.1, 0.9, stats_text, 'FontSize', 10, 'VerticalAlignment', 'top');
        end
        
        % 元素箱线图函数
        function element_boxplot(~, ~)
            fig = figure('Name', '元素箱线图分析', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 选择要显示的元素（最多10个）
            n_display = min(10, length(element_names));
            display_data = data(:, 1:n_display);
            
            % 创建箱线图
            boxplot(display_data, 'Labels', element_names(1:n_display));
            title('元素浓度分布箱线图');
            xlabel('元素');
            ylabel('浓度');
            grid on;
            xtickangle(45);
            
            % 添加统计信息
            stats_text = {'箱线图说明:'; ''; ...
                         '• 箱体: 25%-75%分位数'; ...
                         '• 中位数: 箱体中的线'; ...
                         '• 须: 最小值到最大值'; ...
                         '• 离群值: 单独的点'};
            
            text(0.02, 0.02, stats_text, 'Units', 'normalized', 'FontSize', 10, 'VerticalAlignment', 'bottom');
        end
        
        % 主成分分析函数（简化版）
        function principal_component_analysis(~, ~)
            % 简化版主成分分析，不依赖统计工具箱
            fig = figure('Name', '主成分分析（简化版）', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 数据标准化
            [n_samples, n_elements] = size(data);
            if n_elements < 3
                msgbox('元素数量不足，无法进行主成分分析', '数据不足', 'warn');
                return;
            end
            
            % 标准化数据
            data_std = zeros(size(data));
            for i = 1:n_elements
                data_std(:, i) = (data(:, i) - mean(data(:, i))) / std(data(:, i));
            end
            
            % 计算协方差矩阵
            cov_matrix = (data_std' * data_std) / (n_samples - 1);
            
            % 使用eig函数计算特征值和特征向量（MATLAB内置函数）
            [eigenvectors, eigenvalues] = eig(cov_matrix);
            
            % 对特征值排序
            [eigenvalues, idx] = sort(diag(eigenvalues), 'descend');
            eigenvectors = eigenvectors(:, idx);
            
            % 计算主成分得分
            pc_scores = data_std * eigenvectors;
            
            % 贡献率
            explained_variance = eigenvalues / sum(eigenvalues) * 100;
            
            % 绘制结果
            % 1. 贡献率图
            subplot(2, 2, 1);
            bar(1:length(eigenvalues), explained_variance);
            title('主成分贡献率');
            xlabel('主成分');
            ylabel('贡献率 (%)');
            grid on;
            
            % 2. 累计贡献率
            subplot(2, 2, 2);
            plot(1:length(eigenvalues), cumsum(explained_variance), 'o-', 'LineWidth', 2);
            title('累计贡献率');
            xlabel('主成分');
            ylabel('累计贡献率 (%)');
            grid on;
            
            % 3. 主成分载荷图
            subplot(2, 2, 3);
            bar(1:n_elements, eigenvectors(:, 1), 'FaceColor', [0.2, 0.6, 0.8]);
            hold on;
            bar(1:n_elements, eigenvectors(:, 2), 'FaceColor', [0.8, 0.2, 0.2]);
            title('主成分载荷');
            xlabel('元素');
            ylabel('载荷系数');
            set(gca, 'XTick', 1:n_elements, 'XTickLabel', element_names);
            xtickangle(45);
            legend('PC1', 'PC2', 'Location', 'best');
            grid on;
            hold off;
            
            % 4. 主成分得分散点图
            subplot(2, 2, 4);
            scatter(pc_scores(:, 1), pc_scores(:, 2), 50, [0.2, 0.6, 0.8], 'filled');
            title(sprintf('主成分得分散点图 (PC1:%.1f%%, PC2:%.1f%%)', ...
                        explained_variance(1), explained_variance(2)));
            xlabel('PC1');
            ylabel('PC2');
            grid on;
            
            % 添加分析说明
            analysis_text = {'主成分分析说明:'; ''; ...
                           sprintf('• 总方差解释: %.1f%%', sum(explained_variance(1:2))); ...
                           sprintf('• PC1主要贡献元素: %s', get_top_contributors(eigenvectors(:, 1), element_names, 3)); ...
                           sprintf('• PC2主要贡献元素: %s', get_top_contributors(eigenvectors(:, 2), element_names, 3))};
            
            text(0.02, 0.02, analysis_text, 'Units', 'normalized', 'FontSize', 10, 'VerticalAlignment', 'bottom');
        end
        
        % 获取主要贡献元素的辅助函数
        function contributors = get_top_contributors(loadings, names, n)
            [~, idx] = sort(abs(loadings), 'descend');
            contributors = '';
            for i = 1:min(n, length(names))
                if i > 1
                    contributors = [contributors, ', '];
                end
                contributors = [contributors, names{idx(i)}];
            end
        end
        
        % 元素聚类分析函数（简化版）
        function element_clustering(~, ~)
            % 简化版聚类分析，使用相关系数作为距离
            fig = figure('Name', '元素聚类分析（简化版）', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            % 计算元素间的相关系数矩阵
            [n_samples, n_elements] = size(data);
            corr_matrix = zeros(n_elements);
            for i = 1:n_elements
                for j = i:n_elements
                    if i == j
                        corr_matrix(i, j) = 1.0;
                    else
                        r = manual_corr(data(:, i), data(:, j));
                        corr_matrix(i, j) = r;
                        corr_matrix(j, i) = r;
                    end
                end
            end
            
            % 使用相关系数的相反数作为距离
            distance_matrix = 1 - corr_matrix;
            
            % 使用简化的层次聚类（不依赖统计工具箱）
            % 这里使用简单的最近邻聚类
            clusters = cell(n_elements, 1);
            for i = 1:n_elements
                clusters{i} = i;
            end
            
            % 执行聚类
            for k = 1:n_elements-1
                % 找到最相似的两个聚类
                min_dist = inf;
                merge_i = 1;
                merge_j = 2;
                
                for i = 1:length(clusters)
                    for j = i+1:length(clusters)
                        % 计算两个聚类之间的平均距离
                        dist = 0;
                        count = 0;
                        for a = clusters{i}
                            for b = clusters{j}
                                dist = dist + distance_matrix(a, b);
                                count = count + 1;
                            end
                        end
                        avg_dist = dist / count;
                        
                        if avg_dist < min_dist
                            min_dist = avg_dist;
                            merge_i = i;
                            merge_j = j;
                        end
                    end
                end
                
                % 合并聚类
                clusters{merge_i} = [clusters{merge_i}, clusters{merge_j}];
                clusters(merge_j) = [];
            end
            
            % 绘制聚类结果（简化的树状图）
            subplot(2, 1, 1);
            % 这里只是一个示意，实际的树状图需要更复杂的计算
            dendro_data = zeros(n_elements, 2);
            for i = 1:n_elements
                dendro_data(i, 1) = i;
                dendro_data(i, 2) = 0;
            end
            
            plot(dendro_data(:, 1), dendro_data(:, 2), 'o-', 'LineWidth', 2);
            title('元素聚类分析（简化版）');
            xlabel('元素');
            ylabel('距离');
            set(gca, 'XTick', 1:n_elements, 'XTickLabel', element_names);
            xtickangle(45);
            grid on;
            
            % 聚类结果说明
            subplot(2, 1, 2);
            axis off;
            
            cluster_text = {'聚类分析结果:'; ''};
            for i = 1:length(clusters)
                cluster_elements = element_names(clusters{i});
                cluster_text{end+1} = sprintf('聚类%d: %s', i, strjoin(cluster_elements, ', '));
            end
            
            text(0.1, 0.9, cluster_text, 'FontSize', 10, 'VerticalAlignment', 'top');
        end
        
        % 数据质量评估函数
        function data_quality_assessment(~, ~)
            fig = figure('Name', '数据质量评估', ...
                        'NumberTitle', 'off', ...
                        'Position', [200, 200, 1000, 700]);
            
            [n_samples, n_elements] = size(data);
            
            % 1. 数据分布直方图
            subplot(2, 2, 1);
            hist_data = data(:, 1:min(4, n_elements));
            hist(hist_data, 20);
            title('元素浓度分布直方图');
            xlabel('浓度');
            ylabel('频率');
            legend(element_names(1:min(4, n_elements)), 'Location', 'best');
            grid on;
            
            % 2. 数据质量指标
            subplot(2, 2, 2);
            axis off;
            
            % 计算数据质量指标
            data_range = max(data(:)) - min(data(:));
            data_mean = mean(data(:));
            data_std = std(data(:));
            data_skewness = skewness(data(:)); % 偏度
            data_kurtosis = kurtosis(data(:)); % 峰度
            
            quality_text = {'数据质量评估:'; ''; ...
                          sprintf('• 数据范围: %.2f - %.2f', min(data(:)), max(data(:))); ...
                          sprintf('• 平均值: %.2f', data_mean); ...
                          sprintf('• 标准差: %.2f', data_std); ...
                          sprintf('• 偏度: %.3f (0为对称分布)', data_skewness); ...
                          sprintf('• 峰度: %.3f (3为正态分布)', data_kurtosis)};
            
            text(0.1, 0.9, quality_text, 'FontSize', 10, 'VerticalAlignment', 'top');
            
            % 3. 元素相关性热力图
            subplot(2, 2, 3);
            if n_elements > 1
                corr_matrix = zeros(n_elements);
                for i = 1:n_elements
                    for j = i:n_elements
                        if i == j
                            corr_matrix(i, j) = 1.0;
                        else
                            r = manual_corr(data(:, i), data(:, j));
                            corr_matrix(i, j) = r;
                            corr_matrix(j, i) = r;
                        end
                    end
                end
                
                imagesc(corr_matrix, [-1, 1]);
                colorbar;
                title('元素相关性热力图');
                set(gca, 'XTick', 1:n_elements, 'YTick', 1:n_elements, ...
                        'XTickLabel', element_names, 'YTickLabel', element_names);
                xtickangle(45);
            else
                text(0.5, 0.5, '元素数量不足', 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'middle', 'FontSize', 12);
                axis off;
            end
            
            % 4. 数据质量评分
            subplot(2, 2, 4);
            axis off;
            
            % 计算数据质量评分（0-100分）
            % 基于数据的变异性、分布特征等
            variability_score = min(100, max(0, (data_std / data_mean) * 100));
            distribution_score = min(100, max(0, 100 - abs(data_skewness) * 20 - abs(data_kurtosis - 3) * 10));
            completeness_score = 100; % 假设数据完整
            overall_score = (variability_score + distribution_score + completeness_score) / 3;
            
            quality_rating = '';
            if overall_score >= 90
                quality_rating = '优秀';
            elseif overall_score >= 80
                quality_rating = '良好';
            elseif overall_score >= 70
                quality_rating = '中等';
            elseif overall_score >= 60
                quality_rating = '一般';
            else
                quality_rating = '较差';
            end
            
            rating_text = {'数据质量评分:'; ''; ...
                         sprintf('• 变异性评分: %.1f', variability_score); ...
                         sprintf('• 分布评分: %.1f', distribution_score); ...
                         sprintf('• 完整性评分: %.1f', completeness_score); ...
                         ''; ...
                         sprintf('总体评分: %.1f (%s)', overall_score, quality_rating)};
            
            text(0.1, 0.9, rating_text, 'FontSize', 10, 'VerticalAlignment', 'top');
        end
        
        % 简化版偏度计算
        function s = skewness(x)
            x = x(:);
            n = length(x);
            m = mean(x);
            s = sum((x - m).^3) / (n * std(x)^3);
        end
        
        % 简化版峰度计算
        function k = kurtosis(x)
            x = x(:);
            n = length(x);
            m = mean(x);
            k = sum((x - m).^4) / (n * std(x)^4);
        end
    end
    
    % 导出图表回调函数
    function export_plot_callback(fig, target_elem)
        [filename, pathname] = uiputfile({'*.png'; '*.jpg'; '*.pdf'; '*.fig'}, ...
                                       sprintf('保存%s相关分析图表', target_elem));
        if isequal(filename, 0)
            return;
        end
        
        fullpath = fullfile(pathname, filename);
        [~, ~, ext] = fileparts(filename);
        
        try
            switch lower(ext)
                case '.png'
                    print(fig, fullpath, '-dpng', '-r300');
                case '.jpg'
                    print(fig, fullpath, '-djpeg', '-r300');
                case '.pdf'
                    print(fig, fullpath, '-dpdf', '-r300');
                case '.fig'
                    saveas(fig, fullpath, 'fig');
                otherwise
                    error('不支持的文件格式');
            end
            
            msgbox(sprintf('图表已保存至:\n%s', fullpath), '导出成功', 'help');
        catch ME
            msgbox(sprintf('导出失败:\n%s', ME.message), '导出错误', 'error');
        end
    end
    
    % 导出元素对图表回调函数
    function export_pair_plot_callback(fig, elem1, elem2)
        [filename, pathname] = uiputfile({'*.png'; '*.jpg'; '*.pdf'; '*.fig'}, ...
                                       sprintf('保存%s-%s分析图表', elem1, elem2));
        if isequal(filename, 0)
            return;
        end
        
        fullpath = fullfile(pathname, filename);
        [~, ~, ext] = fileparts(filename);
        
        try
            switch lower(ext)
                case '.png'
                    print(fig, fullpath, '-dpng', '-r300');
                case '.jpg'
                    print(fig, fullpath, '-djpeg', '-r300');
                case '.pdf'
                    print(fig, fullpath, '-dpdf', '-r300');
                case '.fig'
                    saveas(fig, fullpath, 'fig');
                otherwise
                    error('不支持的文件格式');
            end
            
            msgbox(sprintf('图表已保存至:\n%s', fullpath), '导出成功', 'help');
        catch ME
            msgbox(sprintf('导出失败:\n%s', ME.message), '导出错误', 'error');
        end
    end
    
    % 导出报告回调函数
    function export_report_callback(fig)
        [filename, pathname] = uiputfile({'*.png'; '*.jpg'; '*.pdf'; '*.fig'}, '保存分析报告');
        if isequal(filename, 0)
            return;
        end
        
        fullpath = fullfile(pathname, filename);
        [~, ~, ext] = fileparts(filename);
        
        try
            switch lower(ext)
                case '.png'
                    print(fig, fullpath, '-dpng', '-r300');
                case '.jpg'
                    print(fig, fullpath, '-djpeg', '-r300');
                case '.pdf'
                    print(fig, fullpath, '-dpdf', '-r300');
                case '.fig'
                    saveas(fig, fullpath, 'fig');
                otherwise
                    error('不支持的文件格式');
            end
            
            msgbox(sprintf('报告已保存至:\n%s', fullpath), '导出成功', 'help');
        catch ME
            msgbox(sprintf('导出失败:\n%s', ME.message), '导出错误', 'error');
        end
    end
end