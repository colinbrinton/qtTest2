#ifndef PATIENTMODEL_H
#define PATIENTMODEL_H

#include <QObject>
#include <QString>
#include <QtQml/qqmlregistration.h>

class PatientModel : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QString firstName READ firstName WRITE setFirstName NOTIFY firstNameChanged)
    Q_PROPERTY(QString lastName READ lastName WRITE setLastName NOTIFY lastNameChanged)
    Q_PROPERTY(QString dateOfBirth READ dateOfBirth WRITE setDateOfBirth NOTIFY dateOfBirthChanged)

public:
    explicit PatientModel(QObject *parent = nullptr);

    QString firstName() const;
    void setFirstName(const QString &value);

    QString lastName() const;
    void setLastName(const QString &value);

    QString dateOfBirth() const;
    void setDateOfBirth(const QString &value);

    Q_INVOKABLE void save();
    Q_INVOKABLE void clear();

signals:
    void firstNameChanged();
    void lastNameChanged();
    void dateOfBirthChanged();
    void saved();

private:
    QString m_firstName;
    QString m_lastName;
    QString m_dateOfBirth;
};

#endif // PATIENTMODEL_H
