package student

import (
	"encoding/json"
	"fmt"
	"math"
	"github.com/adminer32/shuttlecock-action-assessment/services/server-go/internal/model"
	"github.com/adminer32/shuttlecock-action-assessment/services/server-go/internal/router"
	"github.com/adminer32/shuttlecock-action-assessment/services/server-go/pkg/response"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
)

func GetLearningStats(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		studentID := parseUint(c.Param("studentId"))
		var learningHours float64
		var checkinDays int
		var homeworkAvg float64
		var skillPoints int

		deps.DB.Raw(`SELECT COALESCE(ROUND(SUM(learning_hours), 1), 0) FROM student_learning WHERE student_id = ?`, studentID).Scan(&learningHours)
		deps.DB.Raw(`SELECT COUNT(DISTINCT checkin_date) FROM student_checkin WHERE student_id = ? AND checkin_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)`, studentID).Scan(&checkinDays)
		deps.DB.Raw(`SELECT COALESCE(ROUND(AVG(score), 1), 0) FROM homework_scores WHERE student_id = ?`, studentID).Scan(&homeworkAvg)
		deps.DB.Raw(`SELECT COUNT(*) FROM shuttlecock_skills WHERE student_id = ? AND personal_score >= 60`, studentID).Scan(&skillPoints)

		checkinRate := int(math.Min(100, math.Round(float64(checkinDays)/15.0*100)))
		c.JSON(200, gin.H{
			"learning_hours":     learningHours,
			"homework_avg_score": homeworkAvg,
			"checkin_rate":       checkinRate,
			"skill_points":       skillPoints,
		})
	}
}

func GetActionScores(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		studentID := parseUint(c.Param("studentId"))
		type rawRow struct {
			ActionType      string  `gorm:"column:action_type"`
			CurrentScore    float64 `gorm:"column:current_score"`
			HistoryAvgScore float64 `gorm:"column:history_avg_score"`
			RecentScores    string  `gorm:"column:recent_scores"`
			Feedback        string  `gorm:"column:feedback"`
		}
		var rows []rawRow
		deps.DB.Raw(`SELECT action_type, current_score, history_avg_score, recent_scores, feedback
			FROM action_scores WHERE student_id = ? ORDER BY current_score DESC`, studentID).Scan(&rows)

		out := make([]map[string]interface{}, 0, len(rows))
		for _, r := range rows {
			var recent []float64
			_ = json.Unmarshal([]byte(r.RecentScores), &recent)
			var fb []string
			_ = json.Unmarshal([]byte(r.Feedback), &fb)
			out = append(out, map[string]interface{}{
				"action_type":       r.ActionType,
				"current_score":     r.CurrentScore,
				"history_avg_score": r.HistoryAvgScore,
				"recent_scores":     recent,
				"feedback":          fb,
			})
		}
		c.JSON(200, out)
	}
}

func GetShuttlecockSkills(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		studentID := parseUint(c.Param("studentId"))
		type skillRow struct {
			SkillType     string  `gorm:"column:skill_type"`
			PersonalScore float64 `gorm:"column:personal_score"`
			ClassAvgScore float64 `gorm:"column:class_avg_score"`
		}
		var rows []skillRow
		deps.DB.Raw(`SELECT skill_type, personal_score, class_avg_score
			FROM shuttlecock_skills WHERE student_id = ?
			ORDER BY FIELD(skill_type, '盘踢','绷踢','拐踢','磕踢','踏踢','跳踢')`, studentID).Scan(&rows)

		personal := make([]float64, 0, len(rows))
		classAvg := make([]float64, 0, len(rows))
		indicators := make([]map[string]interface{}, 0, len(rows))
		for _, r := range rows {
			personal = append(personal, r.PersonalScore)
			classAvg = append(classAvg, r.ClassAvgScore)
			indicators = append(indicators, map[string]interface{}{"name": r.SkillType, "max": 100})
		}
		response.Success(c, gin.H{
			"personal":   personal,
			"class_avg":  classAvg,
			"indicators": indicators,
		})
	}
}

func GetWeeklyTrend(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		studentID := parseUint(c.Param("studentId"))
		type scoreRow struct {
			Score float64 `gorm:"column:score"`
		}
		var hwScores []scoreRow
		deps.DB.Raw(`SELECT score FROM homework_scores WHERE student_id = ? ORDER BY homework_date ASC LIMIT 4`, studentID).Scan(&hwScores)

		var totalHours float64
		deps.DB.Raw(`SELECT COALESCE(SUM(learning_hours), 0) FROM student_learning WHERE student_id = ?`, studentID).Scan(&totalHours)

		baseHours := []float64{0.20, 0.24, 0.27, 0.29}
		out := make([]map[string]interface{}, 0, 4)
		for i := 0; i < 4; i++ {
			hw := 82.0 + float64(i)*3.0
			if i < len(hwScores) {
				hw = hwScores[i].Score
			}
			hrs := math.Round(totalHours*baseHours[i]*10) / 10
			if hrs == 0 && totalHours == 0 {
				hrs = 0
			}
			out = append(out, map[string]interface{}{
				"week":           fmt.Sprintf("第%d周", i+1),
				"learning_hours": hrs,
				"homework_score": hw,
			})
		}
		c.JSON(200, out)
	}
}

func GetCheckinRecords(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		studentID := parseUint(c.Param("studentId"))
		type row struct {
			CheckinDate time.Time `gorm:"column:checkin_date"`
			Duration    int       `gorm:"column:duration"`
			CheckinType string    `gorm:"column:checkin_type"`
			Score       float64   `gorm:"column:score"`
		}
		var rows []row
		deps.DB.Raw(`SELECT checkin_date, duration, checkin_type, score
			FROM student_checkin WHERE student_id = ?
			ORDER BY checkin_date DESC LIMIT 30`, studentID).Scan(&rows)

		out := make([]map[string]interface{}, 0, len(rows))
		for _, r := range rows {
			out = append(out, map[string]interface{}{
				"checkin_date": r.CheckinDate.Format("2006-01-02"),
				"duration":     math.Round(float64(r.Duration)/3600.0*10) / 10,
				"checkin_type": r.CheckinType,
				"score":        r.Score,
			})
		}
		c.JSON(200, out)
	}
}

func SavePracticeRecord(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		var req struct {
			StudentID  uint   `json:"student_id" binding:"required"`
			ActionType string `json:"action_type" binding:"required"`
			VideoURL   string `json:"video_url"`
			ResultData string `json:"result_data"`
		}
		if err := c.ShouldBindJSON(&req); err != nil {
			response.BadRequest(c, "参数不完整")
			return
		}
		record := model.PracticeRecord{
			StudentID: req.StudentID, ActionType: req.ActionType,
			VideoURL: req.VideoURL, ResultData: req.ResultData,
		}
		deps.DB.Create(&record)
		c.JSON(200, gin.H{"success": true, "record_id": record.ID})
	}
}

func GetPracticeRecords(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		studentID := parseUint(c.Param("studentId"))
		var records []model.PracticeRecord
		deps.DB.Where("student_id = ?", studentID).Order("created_at DESC").Find(&records)
		response.Success(c, records)
	}
}

func GetPracticeRecord(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		recordID := parseUint(c.Param("recordId"))
		var record model.PracticeRecord
		if err := deps.DB.First(&record, recordID).Error; err != nil {
			response.Error(c, "记录不存在")
			return
		}
		response.Success(c, record)
	}
}

func DeletePracticeRecord(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		recordID := parseUint(c.Param("recordId"))
		deps.DB.Delete(&model.PracticeRecord{}, recordID)
		c.JSON(200, gin.H{"success": true})
	}
}

func GetPhysique(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		studentID := parseUint(c.Query("student_id"))
		if studentID == 0 {
			if id, exists := c.Get("user_id"); exists {
				studentID = id.(uint)
			}
		}
		var physique model.StudentPhysique
		if err := deps.DB.Where("student_id = ?", studentID).First(&physique).Error; err != nil {
			response.Success(c, nil)
			return
		}
		response.Success(c, physique)
	}
}

func CreatePhysique(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		var physique model.StudentPhysique
		if err := c.ShouldBindJSON(&physique); err != nil {
			response.BadRequest(c, "参数错误")
			return
		}
		deps.DB.Create(&physique)
		response.SuccessWithMsg(c, "体质数据创建成功", gin.H{"id": physique.ID})
	}
}

func UpdatePhysique(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		var physique map[string]interface{}
		if err := c.ShouldBindJSON(&physique); err != nil {
			response.BadRequest(c, "参数错误")
			return
		}
		studentID := parseUint(c.Query("student_id"))
		deps.DB.Model(&model.StudentPhysique{}).Where("student_id = ?", studentID).Updates(physique)
		response.SuccessWithMsg(c, "体质数据更新成功", nil)
	}
}

func UpdatePhysiqueData(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		UpdatePhysique(deps)(c)
	}
}

func GetProfile(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID, _ := c.Get("user_id")
		var profile model.StudentProfile
		if err := deps.DB.Where("user_id = ?", userID).First(&profile).Error; err != nil {
			response.Success(c, gin.H{})
			return
		}
		response.Success(c, profile)
	}
}

func CreateProfile(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		var profile model.StudentProfile
		if err := c.ShouldBindJSON(&profile); err != nil {
			response.BadRequest(c, "参数错误")
			return
		}
		deps.DB.Create(&profile)
		response.Success(c, profile)
	}
}

func GetUserProfile(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID, _ := c.Get("user_id")
		var user model.User
		deps.DB.First(&user, userID)
		var profile model.StudentProfile
		deps.DB.Where("user_id = ?", userID).First(&profile)
		response.Success(c, gin.H{
			"userId": user.ID, "avatar": user.Avatar, "name": profile.RealName,
			"username": user.Username, "code": profile.StudentID,
			"telephone": user.Telephone, "email": user.Email,
		})
	}
}

func GetCurrentStudentUser(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID, _ := c.Get("user_id")
		var user model.User
		if err := deps.DB.First(&user, userID).Error; err != nil {
			c.JSON(404, gin.H{"success": false, "message": "用户不存在"})
			return
		}
		var profile model.StudentProfile
		deps.DB.Where("user_id = ?", userID).First(&profile)
		avatar := profile.Avatar
		if avatar == "" {
			avatar = user.Avatar
		}
		email := profile.Email
		if email == "" {
			email = user.Email
		}
		studentIDStr := ""
		if profile.StudentID > 0 {
			studentIDStr = strconv.FormatUint(uint64(profile.StudentID), 10)
		}
		c.JSON(200, gin.H{
			"success": true,
			"status":  "success",
			"data": gin.H{
				"id":         user.ID,
				"username":   user.Username,
				"real_name":  profile.RealName,
				"student_id": studentIDStr,
				"avatar":     avatar,
				"email":      email,
				"telephone":  user.Telephone,
				"role":       user.Role,
			},
		})
	}
}

func GetMotionNameAnalysis(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		motionName := c.Query("motionName")
		var result struct {
			AvgFluencyScore      float64 `json:"avgFluencyScore"`
			AvgOverallScore      float64 `json:"avgOverallScore"`
			AvgProficiencyScore float64 `json:"avgProficiencyScore"`
			AvgStabilityScore    float64 `json:"avgStabilityScore"`
		}
		deps.DB.Raw(`SELECT AVG(fluency_score), AVG(overall_score),
			AVG(proficiency_score), AVG(stability_score)
			FROM ai_analysis_result
			WHERE JSON_EXTRACT(analysis_data, '$.action') = ?`, motionName).Scan(&result)
		response.Success(c, result)
	}
}

func GetHistoricalTrends(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		type Trend struct {
			AnalysisDate         string  `json:"analysis_date"`
			AvgOverallScore     float64 `json:"avgOverallScore"`
			AvgStabilityScore   float64 `json:"avgStabilityScore"`
			AvgFluencyScore     float64 `json:"avgFluencyScore"`
			AvgProficiencyScore float64 `json:"avgProficiencyScore"`
		}
		var trends []Trend
		deps.DB.Raw(`SELECT DATE(created_at) as analysis_date,
			AVG(overall_score), AVG(stability_score), AVG(fluency_score), AVG(proficiency_score)
			FROM ai_analysis_result
			WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
			GROUP BY DATE(created_at) ORDER BY analysis_date`).Scan(&trends)
		response.Success(c, trends)
	}
}

func GetStatsByCreateBy(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		var result map[string]map[string]int
		deps.DB.Raw(`SELECT 'notes' as item, COUNT(*) as total_count,
			SUM(CURDATE() = DATE(create_time)) as today_count,
			SUM(create_time >= DATE_SUB(NOW(), INTERVAL 30 DAY)) as last_30_days_count
			FROM ai_transcription_task WHERE 1=1
			UNION ALL
			SELECT 'analysis' as item, COUNT(*) as total_count,
			SUM(CURDATE() = DATE(created_at)) as today_count,
			SUM(created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)) as last_30_days_count
			FROM ai_analysis_result WHERE 1=1`).Scan(&result)
		response.Success(c, result)
	}
}

func parseUint(s string) uint {
	v, _ := strconv.ParseUint(s, 10, 64)
	return uint(v)
}