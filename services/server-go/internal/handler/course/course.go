package course

import (
	"fmt"
	"os"
	"path/filepath"
	"github.com/adminer32/shuttlecock-action-assessment/services/server-go/internal/model"
	"github.com/adminer32/shuttlecock-action-assessment/services/server-go/internal/router"
	"github.com/adminer32/shuttlecock-action-assessment/services/server-go/pkg/response"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
)

func QueryCourses(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		var req struct {
			Param struct {
				ParentCategoryName string `json:"parent_category_name"`
			} `json:"param"`
		}
		c.ShouldBindJSON(&req)

		parentMapping := map[string][]string{
			"基本课程": {"基本动作", "基本技术", "比赛规则", "战术运用"},
			"综合课程": {"单人专项动作", "系列课程"},
		}
		foldersToScan := parentMapping[req.Param.ParentCategoryName]
		if foldersToScan == nil {
			for _, children := range parentMapping {
				foldersToScan = append(foldersToScan, children...)
			}
		}

		categories := make([]map[string]interface{}, 0)
		for _, folderName := range foldersToScan {
			folderPath := filepath.Join(deps.Config.VideoBasePath, folderName)
			if _, err := os.Stat(folderPath); os.IsNotExist(err) {
				continue
			}
			entries, _ := os.ReadDir(folderPath)
			var courses []map[string]interface{}
			for i, entry := range entries {
				if entry.IsDir() || isVideoFile(entry.Name()) {
					courses = append(courses, map[string]interface{}{
						"id": i + 1, "name": stripExt(entry.Name()), "teacherName": "教练",
						"coverImageUrl": "", "enabled": true, "createTime": "",
						"content": "", "description": "",
						"videoUrl": "/videos/" + folderName + "/" + entry.Name(),
						"videoDuration": "00:00", "levelName": "初级",
					})
				}
			}
			if len(courses) > 0 {
				categories = append(categories, map[string]interface{}{
					"subCategoryId": folderName, "subCategoryName": folderName,
					"subCategoryCourse": courses,
				})
			}
		}

		// 若本地视频目录为空，回退到数据库 course_categories + course_infos
		if len(categories) == 0 {
			var subCats []model.CourseCategory
			if len(foldersToScan) > 0 {
				deps.DB.Where("enabled = 1 AND name IN ?", foldersToScan).Order("id ASC").Find(&subCats)
			} else {
				deps.DB.Where("enabled = 1 AND parent_id IS NOT NULL").Order("id ASC").Find(&subCats)
			}
			for _, cat := range subCats {
				var dbCourses []model.CourseInfo
				deps.DB.Where("enabled = 1 AND category_id = ?", cat.ID).Order("id ASC").Find(&dbCourses)
				if len(dbCourses) == 0 {
					continue
				}
				courses := make([]map[string]interface{}, 0, len(dbCourses))
				for _, item := range dbCourses {
					createTime := ""
					if item.CreatedAt != nil {
						createTime = item.CreatedAt.Format("2006-01-02 15:04:05")
					}
					courses = append(courses, map[string]interface{}{
						"id":              item.ID,
						"name":            item.Name,
						"categoryId":      cat.ID,
						"subCategoryName": cat.Name,
						"teacherName":     item.TeacherName,
						"coverImageUrl":   item.CoverImageURL,
						"enabled":         item.Enabled,
						"createTime":      createTime,
						"content":         item.Content,
						"description":     item.Description,
						"videoUrl":        item.VideoURL,
						"videoDuration":   item.VideoDuration,
						"levelName":       item.LevelName,
					})
				}
				categories = append(categories, map[string]interface{}{
					"categoryId":        cat.ID,
					"subCategoryId":     cat.Name,
					"subCategoryName":   cat.Name,
					"subCategoryCourse": courses,
				})
			}
		}

		total := 0
		for _, cat := range categories {
			total += len(cat["subCategoryCourse"].([]map[string]interface{}))
		}
		c.JSON(200, response.Result{Status: "success", Data: gin.H{"list": categories, "total": total}})
	}
}

func GetTeacherLessons(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		type lessonRow struct {
			ID            uint      `gorm:"column:id"`
			ClassID       uint      `gorm:"column:class_id"`
			TeacherID     uint      `gorm:"column:teacher_id"`
			Content       string    `gorm:"column:content"`
			PreviewImage  string    `gorm:"column:preview_image"`
			VideoURL      string    `gorm:"column:video_url"`
			VideoDuration int       `gorm:"column:video_duration"`
			TeacherName   string    `gorm:"column:teacher_name"`
			CreatedAt     time.Time `gorm:"column:created_at"`
		}
		var rows []lessonRow
		deps.DB.Raw(`
			SELECT l.id, l.class_id, l.teacher_id, l.content, l.preview_image,
			       l.video_url, l.video_duration, COALESCE(tp.name, '何小荷') AS teacher_name, l.created_at
			FROM teacher_lesson l
			LEFT JOIN teacher_profile tp ON tp.teacher_id = l.teacher_id
			ORDER BY l.created_at DESC
		`).Scan(&rows)

		result := make([]map[string]interface{}, 0, len(rows))
		for _, r := range rows {
			durStr := fmt.Sprintf("%02d:%02d", r.VideoDuration/60, r.VideoDuration%60)
			result = append(result, map[string]interface{}{
				"id":            strconv.FormatUint(uint64(r.ID), 10),
				"name":          r.Content,
				"videoUrl":      r.VideoURL,
				"coverImageUrl": r.PreviewImage,
				"duration":      durStr,
				"category":      "课堂回放",
				"description":   r.Content,
				"teacherId":     r.TeacherID,
				"teacherName":   r.TeacherName,
				"classId":       r.ClassID,
				"date":          r.CreatedAt.Format("2006-01-02"),
			})
		}
		response.Success(c, result)
	}
}

func GetTeacherLesson(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		lessonID := parseUint(c.Param("lessonId"))
		var course model.CourseInfo
		if err := deps.DB.First(&course, lessonID).Error; err != nil {
			response.Error(c, "课程不存在")
			return
		}
		response.Success(c, course)
	}
}

func GetNoteById(deps *router.Deps) gin.HandlerFunc {
	return func(c *gin.Context) {
		id := c.Query("id")
		if id == "" {
			response.BadRequest(c, "缺少 id")
			return
		}
		var task model.AITranscriptionTask
		if err := deps.DB.Where("id = ? AND deleted = 0", parseUint(id)).First(&task).Error; err != nil {
			response.Error(c, "笔记不存在")
			return
		}
		response.Success(c, map[string]interface{}{
			"id": task.ID, "taskId": task.TaskID, "videoUrl": task.VideoURL,
			"title": task.Title, "autoChapters": task.AutoChapters,
			"summarization": task.Summarization, "meetingAssistance": task.MeetingAssist,
			"personalNote": task.PersonalNote, "taskStatus": task.TaskStatus,
			"createTime": task.CreatedAt.Format("2006-01-02 15:04:05"),
		})
	}
}

func parseUint(s string) uint {
	v, _ := strconv.ParseUint(s, 10, 64)
	return uint(v)
}

func isVideoFile(name string) bool {
	ext := filepath.Ext(name)
	return ext == ".mp4" || ext == ".avi" || ext == ".mov" || ext == ".mkv"
}

func stripExt(name string) string {
	for i := len(name) - 1; i >= 0; i-- {
		if name[i] == '.' {
			return name[:i]
		}
	}
	return name
}